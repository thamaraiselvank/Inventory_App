import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../core/theme.dart';
import '../../data/insights_repository.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../adjustments/adjustment_form_screen.dart';
import '../purchase/purchase_detail_screen.dart';
import '../sale/sale_detail_screen.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'product_form_screen.dart';
import 'stock_widgets.dart';

typedef _ProductData = ({
  Product? product,
  ProductStats stats,
  List<HistoryEntry> history,
  List<PricePoint> prices,
});

/// One product: current stock, cost and sales figures, purchase price trend
/// and the full dated history that explains the stock number.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  Future<_ProductData> _load(AppStore store) async => (
    product: await store.products.get(productId),
    stats: await store.insights.stats(productId),
    history: await store.insights.history(productId),
    prices: await store.insights.priceTrend(productId),
  );

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return Loader<_ProductData>(
      load: () => _load(store),
      builder: (context, data) {
        if (data.product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: context.l10n.productNotFound,
            ),
          );
        }
        return _ProductDetailView(data: data);
      },
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.data});

  final _ProductData data;

  Product get product => data.product!;

  Future<void> _onMenu(BuildContext context, String action) async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    try {
      switch (action) {
        case 'adjust':
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdjustmentFormScreen(product: product),
            ),
          );
        case 'inactive':
          await store.write(() => store.products.setActive(product.id!, false));
          if (context.mounted) {
            showMessage(context, l.markedInactive(product.name));
          }
        case 'active':
          await store.write(() => store.products.setActive(product.id!, true));
          if (context.mounted) {
            showMessage(context, l.activeAgain(product.name));
          }
        case 'delete':
          final ok = await confirm(
            context,
            title: l.deleteProductQ,
            message: l.willBeRemoved(
              '${product.displayName} (${product.code})',
            ),
          );
          if (!ok) return;
          await store.write(() => store.products.delete(product.id!));
          if (context.mounted) {
            Navigator.pop(context);
            showMessage(context, l.productDeleted);
          }
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = product;
    final s = data.stats;
    final unit = p.unit;
    final avgCost = s.avgCostPaise;
    final l = context.l10n;
    final per = l.unitOne(unit);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.product),
        actions: [
          IconButton(
            tooltip: l.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (a) => _onMenu(context, a),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'adjust', child: Text(l.adjustStock)),
              if (p.active)
                PopupMenuItem(value: 'inactive', child: Text(l.markInactive))
              else
                PopupMenuItem(value: 'active', child: Text(l.markActive)),
              PopupMenuItem(value: 'delete', child: Text(l.delete)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Tag(p.code, color: scheme.primary),
                      if (p.itemNo != null)
                        Tag(l.itemNoValue(p.itemNo!), color: scheme.secondary),
                      if (!p.active) Tag(l.inactive, color: scheme.outline),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(p.displayName, style: text.headlineSmall),
                  if (p.category != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      p.category!,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.inStock,
                              style: text.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            StockBadge(product: p, large: true),
                          ],
                        ),
                      ),
                      if (avgCost != null && p.stockMilli > 0)
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l.stockValue,
                                style: text.labelLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.end,
                              ),
                              Text(
                                Money.format(
                                  Money.times(avgCost, p.stockMilli),
                                ),
                                style: text.titleLarge,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SectionLabel(l.buyingSelling),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  label: l.averageCost,
                  value: avgCost == null
                      ? l.notBoughtYet
                      : '${Money.format(avgCost)} / $per',
                ),
                if (s.lastPurchaseDate != null)
                  _InfoRow(
                    label: l.lastBought,
                    value: '${Money.format(s.lastPurchaseCostPaise!)} / $per',
                    detail:
                        '${s.lastPurchaseSupplier} · ${Dates.friendly(s.lastPurchaseDate!, l)}',
                  ),
                _InfoRow(
                  label: l.sellingPrice,
                  value: p.sellingPricePaise == null
                      ? l.notSet
                      : '${Money.format(p.sellingPricePaise!)} / $per',
                  detail:
                      (p.sellingPricePaise != null &&
                          avgCost != null &&
                          avgCost > 0)
                      ? l.marginPer(
                          Money.format(p.sellingPricePaise! - avgCost),
                          l.perUnit(unit),
                        )
                      : null,
                ),
                _InfoRow(
                  label: l.totalBought,
                  value: l.qtyWithUnit(Qty.format(s.purchasedMilli), unit),
                  detail: s.purchasedMilli == 0
                      ? null
                      : Money.format(s.purchasedPaise),
                ),
                _InfoRow(
                  label: l.totalSold,
                  value: l.qtyWithUnit(Qty.format(s.soldMilli), unit),
                  detail: s.soldMilli == 0
                      ? null
                      : '${Money.format(s.soldPaise)} · ${l.lastSale(Dates.friendly(s.lastSaleDate!, l))}',
                ),
                _InfoRow(
                  label: l.openingStock,
                  value: l.qtyWithUnit(Qty.format(p.openingMilli), unit),
                ),
                _InfoRow(
                  label: l.lowStockAlert,
                  value: p.lowStockMilli == null
                      ? l.notSet
                      : l.atQty(
                          l.qtyWithUnit(Qty.format(p.lowStockMilli!), unit),
                        ),
                  last: true,
                ),
              ],
            ),
          ),
          if (data.prices.length >= 2) ...[
            SectionLabel(l.purchasePriceTrend),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SimpleLineChart(
                  formatValue: Money.compact,
                  points: [
                    for (final pt in data.prices)
                      ChartPoint(
                        label: Dates.friendly(pt.date, l),
                        value: pt.costPerUnitPaise,
                        tooltip:
                            '${Dates.display(pt.date, l)} · ${Money.format(pt.costPerUnitPaise)}/$per · ${pt.supplier}',
                      ),
                  ],
                ),
              ),
            ),
          ],
          SectionLabel(l.historyCount(data.history.length)),
          if (data.history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l.noHistoryYet,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < data.history.length; i++)
                    _HistoryRow(
                      entry: data.history[i],
                      unit: unit,
                      last: i == data.history.length - 1 && p.openingMilli == 0,
                    ),
                  if (p.openingMilli > 0)
                    _OpeningRow(openingMilli: p.openingMilli, unit: unit),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.detail,
    this.last = false,
  });

  final String label;
  final String value;
  final String? detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value, style: text.bodyLarge, textAlign: TextAlign.end),
                if (detail != null)
                  Text(
                    detail!,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.end,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One purchase, sale or adjustment, with the stock after it.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.unit,
    required this.last,
  });

  final HistoryEntry entry;
  final StockUnit unit;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final e = entry;
    final l = context.l10n;
    final per = l.unitOne(unit);
    final (IconData icon, String title, String detail) = switch (e.kind) {
      HistoryKind.purchase => (
        Icons.add_shopping_cart,
        l.boughtFrom(e.party ?? ''),
        e.priceBasis == PriceBasis.kg
            ? '${Qty.format(e.weightMilli ?? 0)} ${l.unitKg} × ${Money.format(e.ratePaise!)}/${l.unitKg} = ${Money.format(e.totalPaise!)}'
            : '${Money.format(e.ratePaise!)}/$per · ${Money.format(e.totalPaise!)}',
      ),
      HistoryKind.sale => (
        Icons.point_of_sale,
        e.party == null ? l.sold : l.soldTo(e.party!),
        '${Money.format(e.ratePaise!)}/$per · ${Money.format(e.totalPaise!)}',
      ),
      HistoryKind.adjustment => (
        Icons.tune,
        l.adjustedReason(l.adjustmentReason(e.reason ?? '')),
        '',
      ),
    };
    final qtyColor = e.qtyMilli < 0 ? StockColors.out(scheme) : scheme.primary;
    final Widget? target = switch (e.kind) {
      HistoryKind.purchase => PurchaseDetailScreen(purchaseId: e.refId),
      HistoryKind.sale => SaleDetailScreen(saleId: e.refId),
      HistoryKind.adjustment => null,
    };
    return InkWell(
      onTap: target == null
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => target),
            ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: scheme.surfaceContainerHighest,
              foregroundColor: scheme.onSurfaceVariant,
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    [
                      Dates.friendly(e.date, l),
                      if (detail.isNotEmpty) detail,
                    ].join(' · '),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${e.qtyMilli > 0 ? '+' : ''}${Qty.format(e.qtyMilli)}',
                  style: text.titleMedium?.copyWith(
                    color: qtyColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l.stockAfter(Qty.format(e.balanceMilli)),
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpeningRow extends StatelessWidget {
  const _OpeningRow({required this.openingMilli, required this.unit});

  final int openingMilli;
  final StockUnit unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: scheme.surfaceContainerHighest,
            foregroundColor: scheme.onSurfaceVariant,
            child: const Icon(Icons.flag_outlined, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(context.l10n.openingStock, style: text.titleSmall),
          ),
          Text(
            context.l10n.qtyWithUnit(Qty.format(openingMilli), unit),
            style: text.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
