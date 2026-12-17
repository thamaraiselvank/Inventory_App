import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'purchase_detail_screen.dart';

/// Purchase history list, optionally filtered. Used by the Purchase tab and
/// the supplier detail screen.
class PurchaseList extends StatelessWidget {
  const PurchaseList({
    super.key,
    this.range = DateRange.all,
    this.supplierId,
    this.header,
    this.showSupplier = true,
  });

  final DateRange range;
  final int? supplierId;
  final Widget? header;
  final bool showSupplier;

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return Loader<List<PurchaseSummary>>(
      deps: [range.from, range.to, supplierId],
      load: () => store.purchases.list(range: range, supplierId: supplierId),
      builder: (context, items) {
        final total = items.fold<int>(0, (s, p) => s + p.totalPaise);
        final l = context.l10n;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            ?header,
            if (items.isNotEmpty)
              _TotalBar(
                label: l.purchaseCount(items.length),
                totalPaise: total,
              ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: l.noPurchases,
                  message: l.noPurchasesHint,
                ),
              ),
            for (final p in items) ...[
              PurchaseCard(summary: p, showSupplier: showSupplier),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.label, required this.totalPaise});

  final String label;
  final int totalPaise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Text(
            context.l10n.totalAmount(Money.format(totalPaise)),
            style: text.titleSmall,
          ),
        ],
      ),
    );
  }
}

class PurchaseCard extends StatelessWidget {
  const PurchaseCard({
    super.key,
    required this.summary,
    this.showSupplier = true,
  });

  final PurchaseSummary summary;
  final bool showSupplier;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = summary;
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PurchaseDetailScreen(purchaseId: p.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      showSupplier
                          ? p.supplierName
                          : (p.billNo == null
                                ? l.purchase
                                : l.billNo(p.billNo!)),
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    Money.format(p.totalPaise),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                p.itemsPreview,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(Dates.friendly(p.date, l), style: text.bodySmall),
                  const SizedBox(width: 12),
                  Text(l.itemCount(p.itemCount), style: text.bodySmall),
                  if (showSupplier && p.billNo != null) ...[
                    const SizedBox(width: 12),
                    Text(l.billNo(p.billNo!), style: text.bodySmall),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
