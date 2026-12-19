import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/qty.dart';
import '../../core/theme.dart';
import '../../data/insights_repository.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';

/// Bottom sheet to enter quantity and price for one sold product.
///
/// [availableMilli] is the stock that can be sold in this bill (current
/// stock, plus what this bill already took when editing a saved sale).
Future<SaleLine?> editSaleLine(
  BuildContext context, {
  required Product product,
  required int availableMilli,
  SaleLine? initial,
}) {
  return showModalBottomSheet<SaleLine>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _SaleLineSheet(
      product: product,
      availableMilli: availableMilli,
      initial: initial,
    ),
  );
}

class _SaleLineSheet extends StatefulWidget {
  const _SaleLineSheet({
    required this.product,
    required this.availableMilli,
    this.initial,
  });

  final Product product;
  final int availableMilli;
  final SaleLine? initial;

  @override
  State<_SaleLineSheet> createState() => _SaleLineSheetState();
}

class _SaleLineSheetState extends State<_SaleLineSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _qty;
  late final TextEditingController _rate;
  late final TextEditingController _total;

  /// The product's own number; a change here is saved on the product.
  late final TextEditingController _itemNo;
  bool _totalEdited = false;
  bool _saving = false;

  /// The latest purchase rate, shown (read-only) above the selling price.
  late final Future<LastPurchaseRate?> _bought;

  Product get _p => widget.product;

  @override
  void initState() {
    super.initState();
    _bought = context.read<AppStore>().insights.lastPurchaseRate(_p.id!);
    final l = widget.initial;
    _qty = TextEditingController(
      text: l == null
          ? (_p.unit.allowsDecimal ? '' : '1')
          : Qty.format(l.qtyMilli),
    );
    _rate = TextEditingController(
      text: l != null
          ? Money.toInput(l.ratePaise)
          : (_p.sellingPricePaise == null
                ? ''
                : Money.toInput(_p.sellingPricePaise!)),
    );
    _total = TextEditingController();
    _itemNo = TextEditingController(text: _p.itemNo);
    if (l != null) {
      _total.text = Money.toInput(l.totalPaise);
      final auto = _autoTotal();
      _totalEdited = auto != null && auto != l.totalPaise;
    } else {
      final t = _autoTotal();
      if (t != null) _total.text = Money.toInput(t);
    }
  }

  @override
  void dispose() {
    for (final c in [_qty, _rate, _total, _itemNo]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _autoTotal() {
    final qty = Qty.parse(_qty.text, allowDecimal: _p.unit.allowsDecimal);
    final rate = Money.parse(_rate.text);
    if (qty == null || rate == null) return null;
    return Money.times(rate, qty);
  }

  void _recalc() {
    if (_totalEdited) {
      setState(() {});
      return;
    }
    final t = _autoTotal();
    setState(() => _total.text = t == null ? '' : Money.toInput(t));
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final qty = Qty.parse(_qty.text, allowDecimal: _p.unit.allowsDecimal)!;
    final rate = Money.parse(_rate.text)!;
    final total = Money.parse(_total.text) ?? _autoTotal() ?? 0;
    final itemNo = _itemNo.text.trim();
    if (itemNo != (_p.itemNo ?? '')) {
      final store = context.read<AppStore>();
      setState(() => _saving = true);
      try {
        await store.write(() => store.products.setItemNo(_p.id!, itemNo));
      } catch (e) {
        if (mounted) {
          setState(() => _saving = false);
          showError(context, e);
        }
        return;
      }
      if (!mounted) return;
    }
    Navigator.pop(
      context,
      SaleLine(
        productId: _p.id!,
        qtyMilli: qty,
        ratePaise: rate,
        totalPaise: total,
        productName: _p.displayName,
        productCode: _p.code,
        productItemNo: itemNo.isEmpty ? null : itemNo,
        productUnit: _p.unit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final available = widget.availableMilli;
    final availColor = available <= 0
        ? StockColors.out(scheme)
        : scheme.primary;
    final l = context.l10n;
    final availText = l.qtyWithUnit(Qty.format(available), _p.unit);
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
                _p.code,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: availColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: availColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text('${l.available}: ', style: text.bodyMedium),
                    Text(
                      availText,
                      style: text.titleMedium?.copyWith(
                        color: availColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
                  labelText: l.qtySoldRequired,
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
                  if (q > available) return l.onlyInStock(availText);
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _PurchasePrice(product: _p, bought: _bought),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.sellingPriceRequired,
                  prefixText: '₹ ',
                  suffixText: l.perUnit(_p.unit),
                ),
                onChanged: (_) => _recalc(),
                validator: (v) =>
                    Money.parse(v ?? '') == null ? l.enterPrice : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _itemNo,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l.itemNumber,
                  hintText: l.itemNumberHint,
                  prefixIcon: const Icon(Icons.tag),
                  helperText: l.itemNumberSaleHelper,
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _total,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.amount,
                  prefixText: '₹ ',
                  helperText: _totalEdited
                      ? l.editedDiscount
                      : l.changeForDiscount,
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
                onPressed: available <= 0 || _saving ? null : _submit,
                child: Text(
                  available <= 0
                      ? l.outOfStock
                      : (widget.initial == null ? l.addToSale : l.updateItem),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the product was last bought at, per kg or per piece as on the
/// purchase bill. Shown only; it cannot be edited here.
class _PurchasePrice extends StatelessWidget {
  const _PurchasePrice({required this.product, required this.bought});

  final Product product;
  final Future<LastPurchaseRate?> bought;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return FutureBuilder<LastPurchaseRate?>(
      future: bought,
      builder: (context, snap) {
        final r = snap.data;
        String value;
        String? helper;
        if (snap.connectionState != ConnectionState.done) {
          value = '…';
        } else if (r == null && product.costPricePaise != null) {
          // No purchase recorded yet: the price typed on the product.
          value = l.purchaseRateValue(
            l.perUnit(product.unit),
            Money.format(product.costPricePaise!),
          );
          helper = l.costFromProduct;
        } else if (r == null) {
          value = l.notBoughtYet;
        } else {
          final byKg = r.basis == PriceBasis.kg;
          value = l.purchaseRateValue(
            byKg ? l.perKg : l.perUnit(product.unit),
            Money.format(r.ratePaise),
          );
          final bought = l.boughtOnDate(Dates.display(r.date, l));
          helper = byKg && product.unit != StockUnit.kg
              ? '${l.purchaseCostEach(l.perUnit(product.unit), Money.format(r.costPerUnitPaise))} · $bought'
              : bought;
        }
        return InputDecorator(
          decoration: InputDecoration(
            labelText: l.purchasePrice,
            enabled: false,
            helperText: helper,
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
          ),
          child: Text(value, style: text.titleMedium),
        );
      },
    );
  }
}
