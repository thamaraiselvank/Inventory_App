import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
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
    final qty = Qty.parse(
      _qty.text,
      allowDecimal: _product!.unit.allowsDecimal,
    )!;
    final store = context.read<AppStore>();
    setState(() => _saving = true);
    try {
      await store.write(
        () => store.adjustments.create(
          Adjustment(
            date: _date,
            productId: _product!.id!,
            qtyMilli: _remove ? -qty : qty,
            reason: _reason!,
            notes: _notes.text,
          ),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      showMessage(context, context.l10n.stockAdjusted);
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
    final l = context.l10n;
    return Scaffold(
      bottomNavigationBar: BottomActionBar(
        label: l.saveAdjustment,
        onPressed: _saving ? null : _save,
      ),
      appBar: AppBar(title: Text(l.adjustStock)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            PickerField(
              label: l.productRequired,
              icon: Icons.inventory_2_outlined,
              value: p == null ? null : '${p.displayName} · ${p.code}',
              errorText: _showErrors && p == null ? l.errChooseProduct : null,
              onTap: () async {
                final chosen = await ProductPickerScreen.open(context);
                if (chosen != null) setState(() => _product = chosen);
              },
            ),
            if (p != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  l.currentStock(
                    l.qtyWithUnit(Qty.format(p.stockMilli), p.unit),
                  ),
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.remove),
                  label: Text(l.removeStock),
                ),
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.add),
                  label: Text(l.addStock),
                ),
              ],
              selected: {_remove},
              onSelectionChanged: (s) => setState(() => _remove = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _qty,
              keyboardType: TextInputType.numberWithOptions(
                decimal: p?.unit.allowsDecimal ?? false,
              ),
              decoration: InputDecoration(
                labelText: l.qtyRequired,
                suffixText: p == null ? null : l.unitShort(p.unit),
              ),
              validator: (v) {
                final q = Qty.parse(
                  v ?? '',
                  allowDecimal: p?.unit.allowsDecimal ?? false,
                );
                if (q == null || q <= 0) return l.errEnterQty;
                if (_remove && p != null && q > p.stockMilli) {
                  return l.onlyInStock(
                    l.qtyWithUnit(Qty.format(p.stockMilli), p.unit),
                  );
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DateField(
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            SectionLabel(l.reasonRequired),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final r in Adjustment.reasons)
                  ChoiceChip(
                    label: Text(l.adjustmentReason(r)),
                    selected: _reason == r,
                    onSelected: (_) => setState(() => _reason = r),
                  ),
              ],
            ),
            if (_showErrors && _reason == null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  l.errChooseReason,
                  style: text.bodySmall?.copyWith(color: scheme.error),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.notes,
                hintText: l.optional,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
