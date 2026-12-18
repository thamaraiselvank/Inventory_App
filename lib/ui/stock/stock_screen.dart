import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/insights_repository.dart';
import '../../data/models.dart';
import '../../data/product_repository.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'product_detail_screen.dart';
import 'stock_widgets.dart';

/// Home tab: every product with its current stock, searchable.
class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _query = '';
  StockFilter _filter = StockFilter.all;
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              store.shop?.oneLineName ?? l.tabStock,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              l.tabStock,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) => setState(() => _showInactive = !_showInactive),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'inactive',
                checked: _showInactive,
                child: Text(l.showInactiveProducts),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hint: l.searchCodeOrName,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (_query.isEmpty)
            Loader<DashboardTotals>(
              load: store.insights.dashboard,
              builder: (context, d) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        _SummaryCell(
                          label:
                              '${l.todaysSales}\n${l.billCount(d.todayBills)}',
                          value: Money.format(d.todaySalesPaise),
                        ),
                        _SummaryCell(
                          label: l.salesThisMonth,
                          value: Money.format(d.monthSalesPaise),
                        ),
                        _SummaryCell(
                          label: l.boughtThisMonth,
                          value: Money.format(d.monthPurchasesPaise),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Loader<({int total, int low, int out})>(
            load: store.products.counts,
            builder: (context, c) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  _FilterCard(
                    label: l.allItems,
                    count: c.total,
                    color: scheme.primary,
                    selected: _filter == StockFilter.all,
                    onTap: () => setState(() => _filter = StockFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterCard(
                    label: l.lowStock,
                    count: c.low + c.out,
                    color: StockColors.low(scheme),
                    selected: _filter == StockFilter.low,
                    onTap: () => setState(() => _filter = StockFilter.low),
                  ),
                  const SizedBox(width: 8),
                  _FilterCard(
                    label: l.outOfStock,
                    count: c.out,
                    color: StockColors.out(scheme),
                    selected: _filter == StockFilter.out,
                    onTap: () => setState(() => _filter = StockFilter.out),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Loader<List<Product>>(
              deps: [_query, _filter, _showInactive],
              load: () => store.products.list(
                query: _query,
                filter: _filter,
                includeInactive: _showInactive,
              ),
              builder: (context, products) {
                if (products.isEmpty) {
                  if (_query.isNotEmpty) {
                    return EmptyState(
                      icon: Icons.search_off,
                      title: l.noProductMatches(_query),
                      message: l.tryAnotherCodeOrName,
                    );
                  }
                  if (_filter != StockFilter.all) {
                    return EmptyState(
                      icon: Icons.check_circle_outline,
                      title: l.nothingHere,
                      message: l.allProductsEnoughStock,
                    );
                  }
                  return EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: l.noProductsYet,
                    message: l.noProductsYetHint,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: products.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => ProductTile(
                    product: products[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ProductDetailScreen(productId: products[i].id!),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterCard extends StatelessWidget {
  const _FilterCard({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Material(
        color: selected
            ? color.withValues(alpha: 0.14)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? color
                : scheme.outlineVariant.withValues(alpha: 0.6),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: text.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: text.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              label,
              style: text.labelSmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
