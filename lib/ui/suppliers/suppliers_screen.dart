import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../data/supplier_repository.dart';
import '../../state/app_store.dart';
import '../purchase/purchase_list.dart';
import '../stock/stock_widgets.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'supplier_form_screen.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _query = '';
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.suppliers),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) => setState(() => _showInactive = !_showInactive),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'inactive',
                checked: _showInactive,
                child: Text(l.showInactiveSuppliers),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-supplier',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SupplierFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(l.addSupplier),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hint: l.searchNameOrPhone,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: Loader<List<SupplierWithTotals>>(
              deps: [_query, _showInactive],
              load: () => store.suppliers.listWithTotals(
                query: _query,
                includeInactive: _showInactive,
              ),
              builder: (context, items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: _query.isEmpty
                        ? l.noSuppliersYet
                        : l.noMatchingSupplier,
                    message: _query.isEmpty ? l.noSuppliersHint : null,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final t = items[i];
                    final s = t.supplier;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          foregroundColor: scheme.onSecondaryContainer,
                          child: Text(s.name.characters.first.toUpperCase()),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                s.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!s.active) ...[
                              const SizedBox(width: 8),
                              Tag(l.inactive, color: scheme.outline),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          t.purchaseCount == 0
                              ? (s.phone ?? l.noPurchasesYet)
                              : '${l.purchaseCount(t.purchaseCount)}'
                                    ' · ${l.lastOn(Dates.friendly(t.lastDate!, l))}',
                        ),
                        trailing: t.totalPaise == 0
                            ? null
                            : Text(
                                Money.format(t.totalPaise),
                                style: text.titleSmall,
                              ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SupplierDetailScreen(supplierId: s.id!),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SupplierDetailScreen extends StatelessWidget {
  const SupplierDetailScreen({super.key, required this.supplierId});

  final int supplierId;

  Future<void> _onMenu(BuildContext context, Supplier s, String action) async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    try {
      switch (action) {
        case 'inactive':
          await store.write(() => store.suppliers.setActive(s.id!, false));
        case 'active':
          await store.write(() => store.suppliers.setActive(s.id!, true));
        case 'delete':
          final ok = await confirm(
            context,
            title: l.deleteSupplierQ,
            message: l.willBeRemoved(s.name),
          );
          if (!ok) return;
          await store.write(() => store.suppliers.delete(s.id!));
          if (context.mounted) {
            Navigator.pop(context);
            showMessage(context, l.supplierDeleted);
          }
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
    return Loader<Supplier?>(
      load: () => store.suppliers.get(supplierId),
      builder: (context, s) {
        if (s == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.person_off_outlined,
              title: l.supplierNotFound,
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(l.supplier),
            actions: [
              IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupplierFormScreen(supplier: s),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (a) => _onMenu(context, s, a),
                itemBuilder: (_) => [
                  if (s.active)
                    PopupMenuItem(
                      value: 'inactive',
                      child: Text(l.markInactive),
                    )
                  else
                    PopupMenuItem(value: 'active', child: Text(l.markActive)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ],
          ),
          body: PurchaseList(
            supplierId: s.id,
            showSupplier: false,
            header: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(s.name, style: text.headlineSmall),
                          ),
                          if (!s.active) Tag(l.inactive, color: scheme.outline),
                        ],
                      ),
                      if (s.phone != null)
                        _line(context, Icons.phone_outlined, s.phone!),
                      if (s.address != null)
                        _line(context, Icons.location_on_outlined, s.address!),
                      if (s.notes != null)
                        _line(context, Icons.notes_outlined, s.notes!),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _line(BuildContext context, IconData icon, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
