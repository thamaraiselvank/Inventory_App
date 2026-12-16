import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/save_bar.dart';
import '../widgets/pickers.dart';

/// Add or remove stock with a reason (damage, loss, return, correction).
class AdjustmentFormScreen extends StatefulWidget {
  const AdjustmentFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<AdjustmentFormScreen> createState() => _AdjustmentFormScreenState();
}

class _AdjustmentFormScreenState extends State<AdjustmentFormScreen> {
  final _form = GlobalKey<FormState>();
  final _qty = TextEditingController();
  final _notes = TextEditingController();
  String _date = Dates.today();
  Product? _product;
  bool _remove = true;
  String? _reason;
  bool _saving = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  @override
  void dispose() {
    _qty.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    final valid = _form.currentState!.validate();
    if (!valid || _product == null || _reason == null) return;
    final qty = Qty.parse(_qty.text, allowDecimal: _product!.unit.allowsDecimal)!;
    final store = context.read<AppStore>();
    setState(() => _saving = true);
    try {
      await store.write(() => store.adjustments.create(Adjustment(
            date: _date,
            productId: _product!.id!,
            qtyMilli: _remove ? -qty : qty,
            reason: _reason!,
            notes: _notes.text,
          )));
      if (!mounted) return;
      Navigator.pop(context, true);
      showMessage(context, 'Stock adjusted');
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
    final p = _product;
    return Scaffold(
      bottomNavigationBar: BottomActionBar(
        label: 'Save adjustment',
        onPressed: _saving ? null : _save,
      ),
      appBar: AppBar(title: const Text('Adjust stock')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            PickerField(
              label: 'Product *',
              icon: Icons.inventory_2_outlined,
              value: p == null ? null : '${p.displayName} · ${p.code}',
              errorText: _showErrors && p == null ? 'Please choose a product' : null,
              onTap: () async {
                final chosen = await ProductPickerScreen.open(context);
                if (chosen != null) setState(() => _product = chosen);
              },
            ),
            if (p != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Current stock: ${Qty.format(p.stockMilli)} ${p.unit.short}',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.remove), label: Text('Remove stock')),
                ButtonSegment(value: false, icon: Icon(Icons.add), label: Text('Add stock')),
              ],
              selected: {_remove},
              onSelectionChanged: (s) => setState(() => _remove = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _qty,
              keyboardType: TextInputType.numberWithOptions(decimal: p?.unit.allowsDecimal ?? false),
              decoration: InputDecoration(labelText: 'Quantity *', suffixText: p?.unit.short),
              validator: (v) {
                final q = Qty.parse(v ?? '', allowDecimal: p?.unit.allowsDecimal ?? false);
                if (q == null || q <= 0) return 'Enter a quantity';
                if (_remove && p != null && q > p.stockMilli) {
                  return 'Only ${Qty.format(p.stockMilli)} ${p.unit.short} in stock';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
            const SectionLabel('Reason *'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final r in Adjustment.reasons)
                  ChoiceChip(
                    label: Text(r),
                    selected: _reason == r,
                    onSelected: (_) => setState(() => _reason = r),
                  ),
              ],
            ),
            if (_showErrors && _reason == null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text('Please choose a reason', style: text.bodySmall?.copyWith(color: scheme.error)),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Notes', hintText: 'Optional'),
            ),
          ],
        ),
      ),
    );
  }
}
