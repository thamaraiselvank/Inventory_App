import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/export_actions.dart';
import '../widgets/pickers.dart';
import '../widgets/save_bar.dart';
import 'sale_line_sheet.dart';

/// Record a new sale, or edit an existing one.
class SaleFormScreen extends StatefulWidget {
  const SaleFormScreen({super.key, this.sale});

  final Sale? sale;

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  late String _date;
  late final TextEditingController _customer;
  late final TextEditingController _phone;
  late final TextEditingController _billNo;
  late final TextEditingController _notes;
  late List<SaleLine> _lines;
  late bool _showCustomer;
  bool _saving = false;
  bool _showErrors = false;

  /// Quantities the saved sale already took, by product (when editing).
  late final Map<int, int> _originalQty;

  bool get _editing => widget.sale != null;

  int get _total => _lines.fold(0, (s, l) => s + l.totalPaise);

  @override
  void initState() {
    super.initState();
    final s = widget.sale;
    _date = s?.date ?? Dates.today();
    _customer = TextEditingController(text: s?.customerName);
    _phone = TextEditingController(text: s?.customerPhone);
    _billNo = TextEditingController(text: s?.billNo);
    _notes = TextEditingController(text: s?.notes);
    _lines = List.of(s?.lines ?? const []);
    _showCustomer =
        s != null &&
        (s.customerName != null ||
            s.customerPhone != null ||
            s.billNo != null ||
            s.notes != null);
    _originalQty = {
      for (final l in s?.lines ?? const <SaleLine>[]) l.productId: l.qtyMilli,
    };
  }

  @override
  void dispose() {
    for (final c in [_customer, _phone, _billNo, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  int _available(Product p) => p.stockMilli + (_originalQty[p.id] ?? 0);

  Future<void> _addLine() async {
    final product = await ProductPickerScreen.open(
      context,
      title: context.l10n.whatWasSold,
      excludeIds: _lines.map((l) => l.productId).toSet(),
    );
    if (product == null || !mounted) return;
    final existing = _lines.indexWhere((l) => l.productId == product.id);
    if (existing >= 0) {
      await _editLine(existing);
      return;
    }
    final line = await editSaleLine(
      context,
      product: product,
      availableMilli: _available(product),
    );
    if (line != null) setState(() => _lines.add(line));
  }

  Future<void> _editLine(int index) async {
    final store = context.read<AppStore>();
    final product = await store.products.get(_lines[index].productId);
    if (product == null || !mounted) return;
    final line = await editSaleLine(
      context,
      product: product,
      availableMilli: _available(product),
      initial: _lines[index],
    );
    if (line != null) setState(() => _lines[index] = line);
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    final l = context.l10n;
    if (_lines.isEmpty) {
      showError(context, l.errAddItem);
      return;
    }
    final store = context.read<AppStore>();
    final sale = Sale(
      id: widget.sale?.id,
      date: _date,
      customerName: _customer.text,
      customerPhone: _phone.text,
      billNo: _billNo.text,
      notes: _notes.text,
      lines: _lines,
    );
    setState(() => _saving = true);
    try {
      var id = sale.id;
      if (_editing) {
        await store.write(() => store.sales.update(sale));
      } else {
        id = await store.write(() => store.sales.create(sale));
      }
      if (!mounted) return;
      // The form closes; the bill is opened from the screen underneath.
      final nav = Navigator.of(context);
      nav.pop(true);
      final below = nav.context;
      if (!below.mounted) return;
      showMessage(
        below,
        _editing ? l.saleUpdated : l.saleSaved(Money.format(_total)),
        action: SnackBarAction(
          label: l.bill,
          onPressed: () async {
            final saved = await store.sales.get(id!);
            if (saved == null || !below.mounted) return;
            await billActions(below, saved);
          },
        ),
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
      appBar: AppBar(title: Text(_editing ? l.editSale : l.newSale)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
          SectionLabel(l.itemsSold),
          if (_lines.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l.noItemsSaleHint,
                  style: text.bodyMedium?.copyWith(
                    color: _showErrors ? scheme.error : scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          for (var i = 0; i < _lines.length; i++) ...[
            _SaleLineCard(
              line: _lines[i],
              onTap: () => _editLine(i),
              onRemove: () => setState(() => _lines.removeAt(i)),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          FilledButton.tonalIcon(
            onPressed: _addLine,
            icon: const Icon(Icons.add),
            label: Text(l.addItem),
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          ),
          const SizedBox(height: 16),
          if (!_showCustomer)
            TextButton.icon(
              onPressed: () => setState(() => _showCustomer = true),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: Text(l.addCustomerDetails),
            )
          else ...[
            SectionLabel(l.customerOptional),
            TextField(
              controller: _customer,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.customerName,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l.customerPhone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _billNo,
              decoration: InputDecoration(
                labelText: l.billNoLabel,
                prefixIcon: const Icon(Icons.receipt_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.notes,
                prefixIcon: const Icon(Icons.notes_outlined),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SaveBar(
        label: l.billTotal,
        totalPaise: _total,
        buttonLabel: _editing ? l.saveChanges : l.saveSale,
        onPressed: _saving ? null : _save,
      ),
    );
  }
}

class _SaleLineCard extends StatelessWidget {
  const _SaleLineCard({
    required this.line,
    required this.onTap,
    required this.onRemove,
  });

  final SaleLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final unit = line.productUnit ?? StockUnit.piece;
    final l = context.l10n;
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
                      '${l.qtyWithUnit(Qty.format(line.qtyMilli), unit)} × ${Money.format(line.ratePaise)}',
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
