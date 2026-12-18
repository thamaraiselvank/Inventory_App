import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../data/purchase_repository.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';

/// Bottom sheet to enter quantity and price for one purchased product.
/// Returns the completed [PurchaseLine], or null if cancelled.
Future<PurchaseLine?> editPurchaseLine(
  BuildContext context, {
  required Product product,
  PurchaseLine? initial,
}) {
  return showModalBottomSheet<PurchaseLine>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PurchaseLineSheet(product: product, initial: initial),
  );
}

class _PurchaseLineSheet extends StatefulWidget {
  const _PurchaseLineSheet({required this.product, this.initial});

  final Product product;
  final PurchaseLine? initial;

  @override
  State<_PurchaseLineSheet> createState() => _PurchaseLineSheetState();
}

class _PurchaseLineSheetState extends State<_PurchaseLineSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _qty;
  late final TextEditingController _weight;
  late final TextEditingController _rate;
  late final TextEditingController _total;
  late PriceBasis _basis;
  bool _totalEdited = false;
  PurchaseLine? _last;

  Product get _p => widget.product;
  bool get _unitIsKg => _p.unit == StockUnit.kg;
  bool get _byWeight => _basis == PriceBasis.kg && !_unitIsKg;

  @override
  void initState() {
    super.initState();
    final l = widget.initial;
    _basis = l?.priceBasis ?? PriceBasis.unit;
    _qty = TextEditingController(text: l == null ? '' : Qty.format(l.qtyMilli));
    _weight = TextEditingController(
      text: l?.weightMilli == null ? '' : Qty.format(l!.weightMilli!),
    );
    _rate = TextEditingController(
      text: l == null ? '' : Money.toInput(l.ratePaise),
    );
    _total = TextEditingController(
      text: l == null ? '' : Money.toInput(l.totalPaise),
    );
    if (l != null) {
      final auto = _autoTotal();
      _totalEdited = auto != null && auto != l.totalPaise;
    } else {
      _prefillFromLastPurchase();
    }
  }

  Future<void> _prefillFromLastPurchase() async {
    final last = await context.read<AppStore>().purchases.lastLineFor(_p.id!);
    if (!mounted) return;
    if (last == null) {
      // First purchase: start from the price typed on the product.
      final cost = _p.costPricePaise;
      if (cost != null && _rate.text.isEmpty) {
        setState(() {
          _basis = PriceBasis.unit;
          _rate.text = Money.toInput(cost);
        });
      }
      return;
    }
    setState(() {
      if (_rate.text.isEmpty) {
        _basis = _unitIsKg ? PriceBasis.unit : last.priceBasis;
        _rate.text = Money.toInput(last.ratePaise);
      }
      _last = last;
    });
  }

  @override
  void dispose() {
    for (final c in [_qty, _weight, _rate, _total]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _autoTotal() {
    final qty = Qty.parse(_qty.text, allowDecimal: _p.unit.allowsDecimal);
    final rate = Money.parse(_rate.text);
    if (rate == null) return null;
    if (_byWeight) {
      final w = Qty.parse(_weight.text);
      if (w == null) return null;
      return PurchaseRepository.lineTotal(
        basis: PriceBasis.kg,
        qtyMilli: qty ?? 0,
        weightMilli: w,
        ratePaise: rate,
      );
    }
    if (qty == null) return null;
    return PurchaseRepository.lineTotal(
      basis: PriceBasis.unit,
      qtyMilli: qty,
      ratePaise: rate,
    );
  }

  void _recalc() {
    if (_totalEdited) {
      setState(() {});
      return;
    }
    final t = _autoTotal();
    setState(() => _total.text = t == null ? '' : Money.toInput(t));
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final qty = Qty.parse(_qty.text, allowDecimal: _p.unit.allowsDecimal)!;
    final rate = Money.parse(_rate.text)!;
    final total = Money.parse(_total.text) ?? _autoTotal() ?? 0;
    Navigator.pop(
      context,
      PurchaseLine(
        productId: _p.id!,
        qtyMilli: qty,
        priceBasis: _byWeight ? PriceBasis.kg : PriceBasis.unit,
        weightMilli: _byWeight ? Qty.parse(_weight.text) : null,
        ratePaise: rate,
        totalPaise: total,
        productName: _p.displayName,
        productCode: _p.code,
        productUnit: _p.unit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    final last = _last;
    final lastInfo = last == null
        ? null
        // Placeholders are passed in alphabetical order: per, price.
        : l.lastBoughtAt(
            last.priceBasis == PriceBasis.kg ? l.perKg : l.perUnit(_p.unit),
            Money.format(last.ratePaise),
          );
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_p.displayName, style: text.titleLarge),
              Text(
                '${_p.code} · ${l.inStockQty(l.qtyWithUnit(Qty.format(_p.stockMilli), _p.unit))}',
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _qty,
                autofocus: widget.initial == null,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: _p.unit.allowsDecimal,
                ),
                decoration: InputDecoration(
                  labelText: l.qtyBoughtRequired,
                  suffixText: l.unitShort(_p.unit),
                ),
                onChanged: (_) => _recalc(),
                validator: (v) {
                  final q = Qty.parse(
                    v ?? '',
                    allowDecimal: _p.unit.allowsDecimal,
                  );
                  if (q == null) {
                    return _p.unit.allowsDecimal
                        ? l.errEnterQty
                        : l.enterWholeNumber;
                  }
                  if (q <= 0) return l.mustBeMoreThanZero;
                  return null;
                },
              ),
              if (!_unitIsKg) ...[
                const SizedBox(height: 16),
                Text(l.priceIs, style: text.bodyMedium),
                const SizedBox(height: 8),
                SegmentedButton<PriceBasis>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: PriceBasis.unit,
                      label: Text(l.perUnit(_p.unit)),
                    ),
                    ButtonSegment(
                      value: PriceBasis.kg,
                      label: Text(l.perKgByWeight),
                    ),
                  ],
                  selected: {_basis},
                  onSelectionChanged: (s) {
                    _basis = s.first;
                    _recalc();
                  },
                ),
              ],
              if (_byWeight) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _weight,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l.totalWeightRequired,
                    suffixText: l.unitKg,
                    helperText: l.totalWeightHelper,
                  ),
                  onChanged: (_) => _recalc(),
                  validator: (v) {
                    final w = Qty.parse(v ?? '');
                    if (w == null || w <= 0) return l.enterWeightEg;
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.rateRequired,
                  prefixText: '₹ ',
                  suffixText: _byWeight || _unitIsKg
                      ? l.perKg
                      : l.perUnit(_p.unit),
                  helperText: lastInfo,
                ),
                onChanged: (_) => _recalc(),
                validator: (v) =>
                    Money.parse(v ?? '') == null ? l.enterRate : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _total,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.totalCost,
                  prefixText: '₹ ',
                  helperText: _totalEdited ? l.editedByYou : l.calculatedAuto,
                  suffixIcon: _totalEdited
                      ? IconButton(
                          tooltip: l.recalculate,
                          icon: const Icon(Icons.refresh),
                          onPressed: () {
                            _totalEdited = false;
                            _recalc();
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() => _totalEdited = true),
                validator: (v) =>
                    (v != null && v.trim().isNotEmpty && Money.parse(v) == null)
                    ? l.enterValidAmount
                    : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _submit,
                child: Text(
                  widget.initial == null ? l.addToPurchase : l.updateItem,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
