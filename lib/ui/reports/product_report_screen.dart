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
import '../widgets/common.dart';
import '../widgets/loader.dart';
import '../widgets/pickers.dart';

enum _Sort {
  sales,
  profit,
  bought,
  stockValue;

  String label(AppLocalizations l) => switch (this) {
    sales => l.sales,
    profit => l.profit,
    bought => l.bought,
    stockValue => l.stockValue,
  };
}

/// Per-product table: bought, sold, profit and stock for a period.
class ProductReportScreen extends StatefulWidget {
  const ProductReportScreen({super.key, required this.range});

  final DateRange range;

  @override
  State<ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends State<ProductReportScreen> {
  late DateRange _range = widget.range;
  _Sort _sort = _Sort.sales;

  List<ProductReportRow> _sorted(List<ProductReportRow> rows) {
    int key(ProductReportRow r) => switch (_sort) {
      _Sort.sales => r.soldPaise,
      _Sort.profit => r.profitPaise ?? -1 << 40,
      _Sort.bought => r.boughtPaise,
      _Sort.stockValue => r.stockValuePaise ?? -1,
    };
    return List.of(rows)..sort((a, b) => key(b).compareTo(key(a)));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.productReport)),
      body: Loader<List<ProductReportRow>>(
        deps: [_range.from, _range.to],
        load: () => store.reports.products(_range),
        builder: (context, rows) {
          final sorted = _sorted(rows);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DateRangeChip(
                    value: _range,
                    onChanged: (r) => setState(() => _range = r),
                  ),
                  PopupMenuButton<_Sort>(
                    initialValue: _sort,
                    onSelected: (s) => setState(() => _sort = s),
                    itemBuilder: (_) => [
                      for (final s in _Sort.values)
                        PopupMenuItem(value: s, child: Text(s.label(l))),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.sort, size: 18),
                      label: Text(l.sortBy(_sort.label(l))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (sorted.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: l.noProductsYet,
                  ),
                ),
              for (final r in sorted) ...[
                _ProductReportCard(row: r),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ProductReportCard extends StatelessWidget {
  const _ProductReportCard({required this.row});

  final ProductReportRow row;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final r = row;
    final l = context.l10n;
    String q(int milli) => l.qtyWithUnit(Qty.format(milli), r.product.unit);
    final profit = r.profitPaise;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: r.product.id!),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      r.product.displayName,
                      style: text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Tag(r.product.code, color: scheme.primary),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _Cell(
                    label: l.bought,
                    value: q(r.boughtMilli),
                    detail: r.boughtMilli == 0
                        ? null
                        : Money.format(r.boughtPaise),
                  ),
                  _Cell(
                    label: l.sold,
                    value: q(r.soldMilli),
                    detail: r.soldMilli == 0 ? null : Money.format(r.soldPaise),
                  ),
                  _Cell(
                    label: l.profit,
                    value: profit == null
                        ? (r.soldMilli == 0 ? '—' : l.noCost)
                        : Money.format(profit),
                    valueColor: (profit ?? 0) < 0
                        ? StockColors.out(scheme)
                        : null,
                    detail: profit != null && profit < 0 ? l.loss : null,
                  ),
                  _Cell(
                    label: l.inStock,
                    value: q(r.product.stockMilli),
                    detail: r.stockValuePaise == null
                        ? null
                        : Money.format(r.stockValuePaise!),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    this.detail,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? detail;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
          if (detail != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                detail!,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
