import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/qty.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'adjustment_form_screen.dart';

/// List of stock adjustments, newest first.
class AdjustmentsScreen extends StatelessWidget {
  const AdjustmentsScreen({super.key});

  Future<void> _delete(BuildContext context, Adjustment a) async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.deleteAdjustmentQ,
      message: l.deleteAdjustmentMsg(a.productName ?? ''),
    );
    if (!ok || !context.mounted) return;
    try {
      await store.write(() => store.adjustments.delete(a.id!));
      if (context.mounted) showMessage(context, l.adjustmentDeleted);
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
    return Scaffold(
      appBar: AppBar(title: Text(l.stockAdjustments)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-adjustment',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdjustmentFormScreen()),
        ),
        icon: const Icon(Icons.tune),
        label: Text(l.adjustStock),
      ),
      body: Loader<List<Adjustment>>(
        load: store.adjustments.list,
        builder: (context, items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.tune,
              title: l.noAdjustments,
              message: l.noAdjustmentsHint,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final a = items[i];
              final unit = a.productUnit ?? StockUnit.piece;
              final color = a.qtyMilli < 0
                  ? StockColors.out(scheme)
                  : scheme.primary;
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                  title: Text(a.productName ?? ''),
                  subtitle: Text(
                    '${l.adjustmentReason(a.reason)} · ${Dates.friendly(a.date, l)}${a.notes == null ? '' : '\n${a.notes}'}',
                  ),
                  isThreeLine: a.notes != null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${a.qtyMilli > 0 ? '+' : ''}${l.qtyWithUnit(Qty.format(a.qtyMilli), unit)}',
                        style: text.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        tooltip: l.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, a),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
