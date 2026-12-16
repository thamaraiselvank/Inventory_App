import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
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
    _showCustomer = s != null && (s.customerName != null || s.customerPhone != null || s.billNo != null || s.notes != null);
    _originalQty = {for (final l in s?.lines ?? const <SaleLine>[]) l.productId: l.qtyMilli};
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
      title: 'What was sold?',
      excludeIds: _lines.map((l) => l.productId).toSet(),
    );
    if (product == null || !mounted) return;
    final existing = _lines.indexWhere((l) => l.productId == product.id);
    if (existing >= 0) {
      await _editLine(existing);
      return;
    }
    final line = await editSaleLine(context, product: product, availableMilli: _available(product));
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
    if (_lines.isEmpty) {
      showError(context, 'Add at least one item.');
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
      if (_editing) {
        await store.write(() => store.sales.update(sale));
      } else {
        await store.write(() => store.sales.create(sale));
      }
      if (!mounted) return;
      Navigator.pop(context, true);
      showMessage(context, _editing ? 'Sale updated' : 'Sale saved · ${Money.format(_total)}');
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
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit sale' : 'New sale')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
          const SectionLabel('Items sold'),
          if (_lines.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No items yet. Tap "Add item" to choose what was sold.',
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
            label: const Text('Add item'),
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          ),
          const SizedBox(height: 16),
          if (!_showCustomer)
            TextButton.icon(
              onPressed: () => setState(() => _showCustomer = true),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: const Text('Add customer details (optional)'),
            )
          else ...[
            const SectionLabel('Customer (optional)'),
            TextField(
              controller: _customer,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Customer name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Customer phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _billNo,
              decoration: const InputDecoration(
                labelText: 'Bill no.',
                prefixIcon: Icon(Icons.receipt_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SaveBar(
        label: 'Bill total',
        totalPaise: _total,
        buttonLabel: _editing ? 'Save changes' : 'Save sale',
        onPressed: _saving ? null : _save,
      ),
    );
  }
}

class _SaleLineCard extends StatelessWidget {
  const _SaleLineCard({required this.line, required this.onTap, required this.onRemove});

  final SaleLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final unit = line.productUnit ?? StockUnit.piece;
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
                      '${Qty.format(line.qtyMilli)} ${unit.short} × ${Money.format(line.ratePaise)}',
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(Money.format(line.totalPaise), style: text.titleSmall),
              IconButton(tooltip: 'Remove', icon: const Icon(Icons.close), onPressed: onRemove),
            ],
          ),
        ),
      ),
    );
  }
}
