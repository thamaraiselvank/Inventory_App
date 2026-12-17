import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'purchase_form_screen.dart';

class PurchaseDetailScreen extends StatelessWidget {
  const PurchaseDetailScreen({super.key, required this.purchaseId});

  final int purchaseId;

  Future<void> _delete(BuildContext context, Purchase p) async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.deletePurchaseQ,
      message: l.deletePurchaseMsg,
    );
    if (!ok || !context.mounted) return;
    try {
      await store.write(() => store.purchases.delete(p.id!));
      if (context.mounted) {
        Navigator.pop(context);
        showMessage(context, l.purchaseDeleted);
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Loader<Purchase?>(
      load: () => store.purchases.get(purchaseId),
      builder: (context, p) {
        if (p == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l.errPurchaseNotFound,
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(l.purchase),
            actions: [
              IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PurchaseFormScreen(purchase: p),
                  ),
                ),
              ),
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, p),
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
                      Text(p.supplierName ?? '', style: text.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        [
                          Dates.display(p.date, l),
                          if (p.billNo != null) l.billNo(p.billNo!),
                        ].join('  ·  '),
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.total,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        Money.format(p.totalPaise),
                        style: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SectionLabel(l.itemCount(p.lines.length)),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < p.lines.length; i++)
                      _LineRow(line: p.lines[i], last: i == p.lines.length - 1),
                  ],
                ),
              ),
              if (p.notes != null) ...[
                SectionLabel(l.notes),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(p.notes!),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.last});

  final PurchaseLine line;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final unit = line.productUnit ?? StockUnit.piece;
    final l = context.l10n;
    final rate = line.priceBasis == PriceBasis.kg
        ? '${Qty.format(line.weightMilli ?? 0)} ${l.unitKg} × ${Money.format(line.ratePaise)}/${l.unitKg}'
        : '${Money.format(line.ratePaise)} ${l.perUnit(unit)}';
    final perUnit = line.priceBasis == PriceBasis.kg && unit != StockUnit.kg
        ? '  ·  ${Money.format(line.costPerUnitPaise)}/${l.unitOne(unit)}'
        : '';
    return Container(
      padding: const EdgeInsets.all(16),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName ?? '', style: text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${line.productCode}  ·  ${l.qtyWithUnit(Qty.format(line.qtyMilli), unit)}',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '$rate$perUnit',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(Money.format(line.totalPaise), style: text.titleSmall),
        ],
      ),
    );
  }
}
