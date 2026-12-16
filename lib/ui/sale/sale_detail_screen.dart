import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'sale_form_screen.dart';

class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.saleId});

  final int saleId;

  Future<void> _delete(BuildContext context, Sale s) async {
    final store = context.read<AppStore>();
    final ok = await confirm(
      context,
      title: 'Delete sale?',
      message: 'The items in this sale will be added back to stock.',
    );
    if (!ok || !context.mounted) return;
    try {
      await store.write(() => store.sales.delete(s.id!));
      if (context.mounted) {
        Navigator.pop(context);
        showMessage(context, 'Sale deleted · stock restored');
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
    return Loader<Sale?>(
      load: () => store.sales.get(saleId),
      builder: (context, s) {
        if (s == null) {
          return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.point_of_sale_outlined, title: 'Sale not found'));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text('Sale #${s.id}'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SaleFormScreen(sale: s)),
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, s),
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
                      Text(s.customerName ?? 'Walk-in customer', style: text.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        [
                          Dates.display(s.date),
                          if (s.customerPhone != null) s.customerPhone!,
                          if (s.billNo != null) 'Bill ${s.billNo}',
                        ].join('  ·  '),
                        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      Text('Bill total', style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
                      Text(Money.format(s.totalPaise),
                          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              SectionLabel('${s.lines.length} item${s.lines.length == 1 ? '' : 's'}'),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < s.lines.length; i++)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: i == s.lines.length - 1
                              ? null
                              : Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.lines[i].productName ?? '', style: text.titleSmall),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${s.lines[i].productCode}  ·  ${Qty.format(s.lines[i].qtyMilli)} '
                                    '${(s.lines[i].productUnit ?? StockUnit.piece).short} × ${Money.format(s.lines[i].ratePaise)}',
                                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            Text(Money.format(s.lines[i].totalPaise), style: text.titleSmall),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (s.notes != null) ...[
                const SectionLabel('Notes'),
                Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(s.notes!))),
              ],
            ],
          ),
        );
      },
    );
  }
}
