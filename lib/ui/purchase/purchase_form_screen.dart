import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/pickers.dart';
import '../widgets/save_bar.dart';
import 'purchase_line_sheet.dart';

/// Record a new purchase, or edit an existing one.
class PurchaseFormScreen extends StatefulWidget {
  const PurchaseFormScreen({super.key, this.purchase});

  final Purchase? purchase;

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  late String _date;
  Supplier? _supplier;
  late final TextEditingController _billNo;
  late final TextEditingController _notes;
  late List<PurchaseLine> _lines;
  bool _saving = false;
  bool _showErrors = false;

  bool get _editing => widget.purchase != null;

  int get _total => _lines.fold(0, (s, l) => s + l.totalPaise);

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    _date = p?.date ?? Dates.today();
    _billNo = TextEditingController(text: p?.billNo);
    _notes = TextEditingController(text: p?.notes);
    _lines = List.of(p?.lines ?? const []);
    final store = context.read<AppStore>();
    if (p != null) {
      store.suppliers.get(p.supplierId).then((s) {
        if (mounted) setState(() => _supplier = s);
      });
    } else {
      _loadLastSupplier(store);
    }
  }

  Future<void> _loadLastSupplier(AppStore store) async {
    final id = int.tryParse(await store.settings.get('last_supplier_id') ?? '');
    if (id == null) return;
    final s = await store.suppliers.get(id);
    if (mounted && s != null && s.active && _supplier == null) {
      setState(() => _supplier = s);
    }
  }

  @override
  void dispose() {
    _billNo.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _addLine() async {
    final product = await ProductPickerScreen.open(
      context,
      excludeIds: _lines.map((l) => l.productId).toSet(),
    );
    if (product == null || !mounted) return;
    final existing = _lines.indexWhere((l) => l.productId == product.id);
    if (existing >= 0) {
      await _editLine(existing);
      return;
    }
    final line = await editPurchaseLine(context, product: product);
    if (line != null) setState(() => _lines.add(line));
  }

  Future<void> _editLine(int index) async {
    final store = context.read<AppStore>();
    final product = await store.products.get(_lines[index].productId);
    if (product == null || !mounted) return;
    final line = await editPurchaseLine(
      context,
      product: product,
      initial: _lines[index],
    );
    if (line != null) setState(() => _lines[index] = line);
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    final l = context.l10n;
    if (_supplier == null) {
      showError(context, l.errChooseSupplier);
      return;
    }
    if (_lines.isEmpty) {
      showError(context, l.errAddItem);
      return;
    }
    final store = context.read<AppStore>();
    final purchase = Purchase(
      id: widget.purchase?.id,
      date: _date,
      supplierId: _supplier!.id!,
      billNo: _billNo.text,
      notes: _notes.text,
      lines: _lines,
    );
    setState(() => _saving = true);
    try {
      if (_editing) {
        await store.write(() => store.purchases.update(purchase));
      } else {
        await store.write(() => store.purchases.create(purchase));
      }
      await store.settings.set('last_supplier_id', '${_supplier!.id}');
      if (!mounted) return;
      Navigator.pop(context, true);
      showMessage(
        context,
        _editing
            ? l.purchaseUpdated
            : l.purchaseSaved(l.itemCount(_lines.length)),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editPurchase : l.newPurchase)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
          const SizedBox(height: 12),
          PickerField(
            label: l.supplierRequired,
            icon: Icons.local_shipping_outlined,
            value: _supplier?.name,
            errorText: _showErrors && _supplier == null
                ? l.errChooseSupplier
                : null,
            onTap: () async {
              final s = await pickSupplier(context);
              if (s != null) setState(() => _supplier = s);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _billNo,
            decoration: InputDecoration(
              labelText: l.supplierBillNo,
              hintText: l.optional,
              prefixIcon: const Icon(Icons.receipt_outlined),
            ),
          ),
          SectionLabel(l.items),
          if (_lines.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l.noItemsPurchaseHint,
                  style: text.bodyMedium?.copyWith(
                    color: _showErrors ? scheme.error : scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          for (var i = 0; i < _lines.length; i++) ...[
            _LineCard(
              line: _lines[i],
              onTap: () => _editLine(i),
              onRemove: () => setState(() => _lines.removeAt(i)),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: _addLine,
            icon: const Icon(Icons.add),
            label: Text(l.addItem),
          ),
          SectionLabel(l.notes),
          TextField(
            controller: _notes,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l.optional),
          ),
        ],
      ),
      bottomNavigationBar: SaveBar(
        label: l.total,
        totalPaise: _total,
        buttonLabel: _editing ? l.saveChanges : l.savePurchase,
        onPressed: _saving ? null : _save,
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.line,
    required this.onTap,
    required this.onRemove,
  });

  final PurchaseLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final unit = line.productUnit ?? StockUnit.piece;
    final l = context.l10n;
    final rateText = line.priceBasis == PriceBasis.kg
        ? '${Qty.format(line.weightMilli ?? 0)} ${l.unitKg} × ${Money.format(line.ratePaise)}/${l.unitKg}'
        : '${Qty.format(line.qtyMilli)} × ${Money.format(line.ratePaise)}';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.productName ?? '', style: text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '+${l.qtyWithUnit(Qty.format(line.qtyMilli), unit)}  ·  $rateText',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(Money.format(line.totalPaise), style: text.titleSmall),
              IconButton(
                tooltip: l.remove,
                icon: const Icon(Icons.close),
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
