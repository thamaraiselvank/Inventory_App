import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../core/theme.dart';
import '../../data/report_repository.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../stock/product_detail_screen.dart';
import '../suppliers/suppliers_screen.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/export_actions.dart';
import '../widgets/loader.dart';
import '../widgets/pickers.dart';
import 'product_report_screen.dart';
import 'slow_movers_screen.dart';

typedef _ReportData = ({
  ReportSummary summary,
  List<SalesBucket> sales,
  List<ProductReportRow> products,
  List<SlowMover> slow,
  List<SupplierTotal> suppliers,
});

/// Reports tab: how the shop is doing over a chosen period.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateRange _range = DateRange.thisMonth();
  int _slowDays = 30;

  Future<_ReportData> _load(AppStore store) async => (
    summary: await store.reports.summary(_range),
    sales: await store.reports.salesOverTime(_range),
    products: await store.reports.products(_range),
    slow: await store.reports.slowMovers(_slowDays),
    suppliers: await store.reports.suppliers(_range),
  );

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabReports),
        actions: [
          IconButton(
            tooltip: l.export,
            icon: const Icon(Icons.ios_share),
            onPressed: () => exportReport(context, _range),
          ),
        ],
      ),
      body: Loader<_ReportData>(
        deps: [_range.from, _range.to, _slowDays],
        load: () => _load(store),
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: DateRangeChip(
                value: _range,
                onChanged: (r) => setState(() => _range = r),
              ),
            ),
            const SizedBox(height: 8),
            _Kpis(summary: d.summary),
            SectionLabel(l.salesOverTime),
            _SalesChartCard(buckets: d.sales),
            SectionLabel(l.topSelling),
            _TopSellers(rows: d.products, range: _range),
            SectionLabel(l.notSoldInDays(_slowDays)),
            _SlowMoversCard(
              items: d.slow,
              days: _slowDays,
              onDays: (v) => setState(() => _slowDays = v),
            ),
            SectionLabel(l.purchasesBySupplier),
            _SuppliersCard(items: d.suppliers),
          ],
        ),
      ),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.summary});

  final ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            _Kpi(
              label: l.sales,
              value: Money.format(s.salesPaise),
              detail: l.billCount(s.billCount),
              highlight: true,
            ),
            const SizedBox(width: 8),
            _Kpi(
              label: l.profit,
              value: Money.format(s.profitPaise),
              valueColor: s.profitPaise < 0 ? StockColors.out(scheme) : null,
              detail: s.salesWithoutCostPaise > 0
                  ? l.excludesNoCost(Money.format(s.salesWithoutCostPaise))
                  : (s.salesPaise > 0 && s.profitPaise >= 0
                        ? l.percentOfSales(
                            (s.profitPaise * 100 / s.salesPaise).round(),
                          )
                        : l.salesMinusCost),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _Kpi(
              label: l.purchases,
              value: Money.format(s.purchasesPaise),
              detail: l.billCount(s.purchaseCount),
            ),
            const SizedBox(width: 8),
            _Kpi(
              label: l.stockValueNow,
              value: Money.format(s.stockValuePaise),
              detail: s.productsWithoutCost > 0
                  ? l.itemsWithNoCost(s.productsWithoutCost)
                  : l.atAverageCost,
            ),
          ],
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.value,
    required this.detail,
    this.highlight = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final String detail;
  final bool highlight;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = highlight ? scheme.onPrimaryContainer : scheme.onSurface;
    final sub = highlight ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Expanded(
      child: Card(
        color: highlight ? scheme.primaryContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.labelLarge?.copyWith(color: sub)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: text.headlineSmall?.copyWith(
                    color: valueColor ?? fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: text.bodySmall?.copyWith(color: sub),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SalesChartCard extends StatelessWidget {
  const _SalesChartCard({required this.buckets});

  final List<SalesBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hasSales = buckets.any((b) => b.totalPaise > 0);
    final monthly = buckets.isNotEmpty && buckets.first.monthly;
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: !hasSales
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    l.noSalesInPeriod,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    monthly ? l.perMonth : l.perDay,
                    style: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SimpleBarChart(
                    formatValue: Money.compact,
                    points: [
                      for (final b in buckets)
                        ChartPoint(
                          label: Dates.format(
                            Dates.fromStore(b.start),
                            monthly ? 'MMM yy' : 'd MMM',
                            l,
                          ),
                          value: b.totalPaise,
                          tooltip:
                              '${monthly ? Dates.format(Dates.fromStore(b.start), 'MMMM yyyy', l) : Dates.display(b.start, l)}'
                              ' · ${Money.format(b.totalPaise)}',
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

/// Top 5 products by sales value, each with a thin bar showing its share
/// of the best seller (one hue: magnitude, not identity).
class _TopSellers extends StatelessWidget {
  const _TopSellers({required this.rows, required this.range});

  final List<ProductReportRow> rows;
  final DateRange range;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sold = rows.where((r) => r.soldMilli > 0).toList()
      ..sort((a, b) => b.soldPaise.compareTo(a.soldPaise));
    final top = sold.take(5).toList();
    final l = context.l10n;
    final max = top.isEmpty ? 1 : top.first.soldPaise;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (top.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l.nothingSoldInPeriod,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (var i = 0; i < top.length; i++)
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailScreen(productId: top[i].product.id!),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            '${i + 1}',
                            style: text.titleSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            top[i].product.displayName,
                            style: text.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          Money.format(top[i].soldPaise),
                          style: text.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: top[i].soldPaise / max,
                                minHeight: 6,
                                color: scheme.primary,
                                backgroundColor: scheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l.qtySold(
                              l.qtyWithUnit(
                                Qty.format(top[i].soldMilli),
                                top[i].product.unit,
                              ),
                            ),
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Divider(height: 1),
          ListTile(
            title: Text(l.allProductsReport),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductReportScreen(range: range),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlowMoversCard extends StatelessWidget {
  const _SlowMoversCard({
    required this.items,
    required this.days,
    required this.onDays,
  });

  final List<SlowMover> items;
  final int days;
  final ValueChanged<int> onDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Wrap(
              spacing: 8,
              children: [
                for (final d in const [15, 30, 60, 90])
                  ChoiceChip(
                    label: Text(l.daysCount(d)),
                    selected: d == days,
                    onSelected: (_) => onDays(d),
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l.everythingSold(days),
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          for (final m in items.take(5)) SlowMoverTile(item: m),
          if (items.length > 5) ...[
            const Divider(height: 1),
            ListTile(
              title: Text(l.seeAll(items.length)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SlowMoversScreen(items: items, days: days),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuppliersCard extends StatelessWidget {
  const _SuppliersCard({required this.items});

  final List<SupplierTotal> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l.noPurchasesInPeriod,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final s in items.take(5))
            ListTile(
              title: Text(s.name),
              subtitle: Text(l.purchaseCount(s.purchaseCount)),
              trailing: Text(
                Money.format(s.totalPaise),
                style: text.titleSmall,
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      SupplierDetailScreen(supplierId: s.supplierId),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
