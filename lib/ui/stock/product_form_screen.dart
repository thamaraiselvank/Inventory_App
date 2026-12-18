import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/app_exception.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/save_bar.dart';

/// Add a new product or edit an existing one.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.initialCode});

  final Product? product;

  /// Pre-fills the code (e.g. when adding from a search with no results).
  final String? initialCode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _itemNo;
  late final TextEditingController _name;
  late final TextEditingController _size;
  late final TextEditingController _category;
  late final TextEditingController _opening;
  late final TextEditingController _price;
  late final TextEditingController _cost;
  late final TextEditingController _lowStock;
  late StockUnit _unit;
  String? _codeError;
  bool _saving = false;
  bool _unitLocked = false;
  List<String> _categories = const [];

  bool get _editing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _code = TextEditingController(text: p?.code ?? widget.initialCode);
    _itemNo = TextEditingController(text: p?.itemNo);
    _name = TextEditingController(text: p?.name);
    _size = TextEditingController(text: p?.size);
    _category = TextEditingController(text: p?.category);
    _opening = TextEditingController(
      text: p == null
          ? ''
          : (p.openingMilli == 0 ? '' : Qty.format(p.openingMilli)),
    );
    _price = TextEditingController(
      text: p?.sellingPricePaise == null
          ? ''
          : Money.toInput(p!.sellingPricePaise!),
    );
    _cost = TextEditingController(
      text: p?.costPricePaise == null ? '' : Money.toInput(p!.costPricePaise!),
    );
    _lowStock = TextEditingController(
      text: p?.lowStockMilli == null ? '' : Qty.format(p!.lowStockMilli!),
    );
    _unit = p?.unit ?? StockUnit.piece;
    final store = context.read<AppStore>();
    store.products.categories().then((c) {
      if (mounted) setState(() => _categories = c);
    });
    if (p != null) {
      store.products.hasTransactions(p.id!).then((used) {
        if (mounted) setState(() => _unitLocked = used);
      });
    }
  }

  @override
  void dispose() {
    for (final c in [
      _code,
      _itemNo,
      _name,
      _size,
      _category,
      _opening,
      _price,
      _cost,
      _lowStock,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _qtyValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (Qty.parse(v, allowDecimal: _unit.allowsDecimal) == null) {
      return _unit.allowsDecimal
          ? context.l10n.enterNumberEg
          : context.l10n.enterWholeNumber;
    }
    return null;
  }

  Future<void> _save() async {
    setState(() => _codeError = null);
    if (!_form.currentState!.validate()) return;
    final store = context.read<AppStore>();
    final allowDec = _unit.allowsDecimal;
    final product = Product(
      id: widget.product?.id,
      code: _code.text,
      itemNo: _itemNo.text,
      name: _name.text,
      size: _size.text,
      category: _category.text,
      unit: _unit,
      openingMilli: Qty.parse(_opening.text, allowDecimal: allowDec) ?? 0,
      sellingPricePaise: Money.parse(_price.text),
      costPricePaise: Money.parse(_cost.text),
      lowStockMilli: Qty.parse(_lowStock.text, allowDecimal: allowDec),
      active: widget.product?.active ?? true,
    );

    final owner = await store.products.findByCode(
      product.code,
      excludeId: product.id,
    );
    if (owner != null) {
      setState(
        () => _codeError = context.l10n.alreadyUsedBy(owner.displayName),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      int id;
      if (_editing) {
        await store.write(() => store.products.update(product));
        id = product.id!;
      } else {
        id = await store.write(() => store.products.insert(product));
      }
      if (!mounted) return;
      // Returns the product id so pickers can select a just-added product.
      final l = context.l10n;
      Navigator.pop(context, id);
      showMessage(
        context,
        _editing ? l.productUpdated : l.nameAdded(product.name),
      );
    } on AppException catch (e) {
      if (mounted) showError(context, e);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Scaffold(
      bottomNavigationBar: BottomActionBar(
        label: _editing ? l.saveChanges : l.addProduct,
        onPressed: _saving ? null : _save,
      ),
      appBar: AppBar(title: Text(_editing ? l.editProduct : l.addProduct)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              SectionLabel(l.product),
              TextFormField(
                controller: _code,
                autofocus: !_editing && widget.initialCode == null,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l.productCodeRequired,
                  hintText: l.productCodeHint,
                  prefixIcon: const Icon(Icons.qr_code_2),
                  errorText: _codeError,
                  helperText: l.productCodeHelper,
                ),
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.pleaseEnterCode : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _itemNo,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l.itemNumber,
                  hintText: l.itemNumberHint,
                  prefixIcon: const Icon(Icons.tag),
                  helperText: l.itemNumberHelper,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                autofocus: widget.initialCode != null,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l.productNameRequired,
                  hintText: l.productNameHint,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l.pleaseEnterProductName
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _size,
                      decoration: InputDecoration(
                        labelText: l.sizeVariant,
                        hintText: l.sizeHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CategoryField(
                      controller: _category,
                      options: _categories,
                    ),
                  ),
                ],
              ),
              SectionLabel(l.tabStock),
              Text(
                l.countStockIn,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final u in StockUnit.values)
                    ChoiceChip(
                      label: Text(l.unitName(u)),
                      selected: _unit == u,
                      onSelected: _unitLocked
                          ? null
                          : (_) => setState(() => _unit = u),
                    ),
                ],
              ),
              if (_unitLocked)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l.unitLockedHint,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _opening,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: _unit.allowsDecimal,
                      ),
                      decoration: InputDecoration(
                        labelText: l.openingStock,
                        hintText: '0',
                        suffixText: l.unitShort(_unit),
                        helperText: l.alreadyInShop,
                      ),
                      validator: _qtyValidator,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lowStock,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: _unit.allowsDecimal,
                      ),
                      decoration: InputDecoration(
                        labelText: l.lowStockAlert,
                        hintText: l.optional,
                        suffixText: l.unitShort(_unit),
                        helperText: l.warnAtOrBelow,
                      ),
                      validator: _qtyValidator,
                    ),
                  ),
                ],
              ),
              SectionLabel(l.price),
              TextFormField(
                controller: _cost,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.purchasePrice,
                  hintText: l.optional,
                  prefixText: '₹ ',
                  suffixText: l.perUnit(_unit),
                  helperText: l.costPriceHelper,
                  helperMaxLines: 2,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  return Money.parse(v) == null ? l.enterValidAmount : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.sellingPrice,
                  hintText: l.optional,
                  prefixText: '₹ ',
                  suffixText: l.perUnit(_unit),
                  helperText: l.sellingPriceHelper,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  return Money.parse(v) == null ? l.enterValidAmount : null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Free-text category with suggestions from existing categories.
class _CategoryField extends StatefulWidget {
  const _CategoryField({required this.controller, required this.options});

  final TextEditingController controller;
  final List<String> options;

  @override
  State<_CategoryField> createState() => _CategoryFieldState();
}

class _CategoryFieldState extends State<_CategoryField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        return widget.options.where(
          (o) => o.toLowerCase().contains(q) && o.toLowerCase() != q,
        );
      },
      fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextFormField(
        controller: ctrl,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: context.l10n.category,
          hintText: context.l10n.categoryHint,
        ),
      ),
      optionsViewBuilder: (context, onSelected, opts) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220, maxWidth: 240),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in opts)
                  ListTile(
                    dense: true,
                    title: Text(o),
                    onTap: () => onSelected(o),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
