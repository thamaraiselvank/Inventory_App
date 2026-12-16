import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../core/theme.dart';
import '../../data/report_repository.dart';
import '../../state/app_store.dart';
import '../stock/product_detail_screen.dart';
import '../suppliers/suppliers_screen.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Loader<_ReportData>(
        deps: [_range.from, _range.to, _slowDays],
        load: () => _load(store),
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: DateRangeChip(value: _range, onChanged: (r) => setState(() => _range = r)),
            ),
            const SizedBox(height: 8),
            _Kpis(summary: d.summary),
            const SectionLabel('Sales over time'),
            _SalesChartCard(buckets: d.sales),
            const SectionLabel('Top selling'),
            _TopSellers(rows: d.products, range: _range),
            SectionLabel('Not sold in $_slowDays days'),
            _SlowMoversCard(
              items: d.slow,
              days: _slowDays,
              onDays: (v) => setState(() => _slowDays = v),
            ),
            const SectionLabel('Purchases by supplier'),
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
    return Column(
      children: [
        Row(
          children: [
            _Kpi(
              label: 'Sales',
              value: Money.format(s.salesPaise),
              detail: '${s.billCount} bill${s.billCount == 1 ? '' : 's'}',
              highlight: true,
            ),
            const SizedBox(width: 8),
            _Kpi(
              label: 'Profit',
              value: Money.format(s.profitPaise),
              valueColor: s.profitPaise < 0 ? StockColors.out(scheme) : null,
              detail: s.salesWithoutCostPaise > 0
                  ? 'Excludes ${Money.format(s.salesWithoutCostPaise)} with no cost'
                  : (s.salesPaise > 0 && s.profitPaise >= 0
                      ? '${(s.profitPaise * 100 / s.salesPaise).round()}% of sales'
                      : 'Sales minus cost'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _Kpi(
              label: 'Purchases',
              value: Money.format(s.purchasesPaise),
              detail: '${s.purchaseCount} bill${s.purchaseCount == 1 ? '' : 's'}',
            ),
            const SizedBox(width: 8),
            _Kpi(
              label: 'Stock value now',
              value: Money.format(s.stockValuePaise),
              detail: s.productsWithoutCost > 0
                  ? '${s.productsWithoutCost} item${s.productsWithoutCost == 1 ? '' : 's'} with no cost'
                  : 'At average cost',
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
                  style: text.headlineSmall?.copyWith(color: valueColor ?? fg, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 2),
              Text(detail, style: text.bodySmall?.copyWith(color: sub), maxLines: 2),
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
    final dayFmt = DateFormat('d MMM');
    final monthFmt = DateFormat('MMM yy');
    final monthLong = DateFormat('MMMM yyyy');
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: !hasSales
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No sales in this period',
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(monthly ? 'Per month' : 'Per day', style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  SimpleBarChart(
                    formatValue: Money.compact,
                    points: [
                      for (final b in buckets)
                        ChartPoint(
                          label: monthly ? monthFmt.format(Dates.fromStore(b.start)) : dayFmt.format(Dates.fromStore(b.start)),
                          value: b.totalPaise,
                          tooltip: '${monthly ? monthLong.format(Dates.fromStore(b.start)) : Dates.display(b.start)}'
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
    final max = top.isEmpty ? 1 : top.first.soldPaise;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (top.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Nothing sold in this period',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          for (var i = 0; i < top.length; i++)
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: top[i].product.id!)),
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
                          child: Text('${i + 1}', style: text.titleSmall?.copyWith(color: scheme.onSurfaceVariant)),
                        ),
                        Expanded(
                          child: Text(top[i].product.displayName,
                              style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Text(Money.format(top[i].soldPaise), style: text.titleSmall),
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
                            '${Qty.format(top[i].soldMilli)} ${top[i].product.unit.short} sold',
                            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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
            title: const Text('All products: bought, sold, profit'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductReportScreen(range: range)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlowMoversCard extends StatelessWidget {
  const _SlowMoversCard({required this.items, required this.days, required this.onDays});

  final List<SlowMover> items;
  final int days;
  final ValueChanged<int> onDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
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
                    label: Text('$d days'),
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
                'Every product in stock sold at least once in the last $days days.',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
          for (final m in items.take(5)) SlowMoverTile(item: m),
          if (items.length > 5) ...[
            const Divider(height: 1),
            ListTile(
              title: Text('See all ${items.length}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SlowMoversScreen(items: items, days: days)),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('No purchases in this period',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          for (final s in items.take(5))
            ListTile(
              title: Text(s.name),
              subtitle: Text('${s.purchaseCount} purchase${s.purchaseCount == 1 ? '' : 's'}'),
              trailing: Text(Money.format(s.totalPaise), style: text.titleSmall),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SupplierDetailScreen(supplierId: s.supplierId)),
              ),
            ),
        ],
      ),
    );
  }
}
