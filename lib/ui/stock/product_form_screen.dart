import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/app_exception.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';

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
  late final TextEditingController _name;
  late final TextEditingController _size;
  late final TextEditingController _category;
  late final TextEditingController _opening;
  late final TextEditingController _price;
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
    _name = TextEditingController(text: p?.name);
    _size = TextEditingController(text: p?.size);
    _category = TextEditingController(text: p?.category);
    _opening = TextEditingController(
      text: p == null ? '' : (p.openingMilli == 0 ? '' : Qty.format(p.openingMilli)),
    );
    _price = TextEditingController(
      text: p?.sellingPricePaise == null ? '' : Money.toInput(p!.sellingPricePaise!),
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
    for (final c in [_code, _name, _size, _category, _opening, _price, _lowStock]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _qtyValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (Qty.parse(v, allowDecimal: _unit.allowsDecimal) == null) {
      return _unit.allowsDecimal ? 'Enter a number, e.g. 2.5' : 'Enter a whole number';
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
      name: _name.text,
      size: _size.text,
      category: _category.text,
      unit: _unit,
      openingMilli: Qty.parse(_opening.text, allowDecimal: allowDec) ?? 0,
      sellingPricePaise: Money.parse(_price.text),
      lowStockMilli: Qty.parse(_lowStock.text, allowDecimal: allowDec),
      active: widget.product?.active ?? true,
    );

    final owner = await store.products.findByCode(product.code, excludeId: product.id);
    if (owner != null) {
      setState(() => _codeError = 'Already used by ${owner.displayName}');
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
      Navigator.pop(context, id);
      showMessage(context, _editing ? 'Product updated' : '${product.name} added');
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
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit product' : 'Add product')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const SectionLabel('Product'),
              TextFormField(
                controller: _code,
                autofocus: !_editing && widget.initialCode == null,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Product code *',
                  hintText: 'e.g. TB-01',
                  prefixIcon: const Icon(Icons.qr_code_2),
                  errorText: _codeError,
                  helperText: 'Must be unique for every product',
                ),
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a product code' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                autofocus: widget.initialCode != null,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Product name *',
                  hintText: 'e.g. Tiffin Box',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter the product name' : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _size,
                      decoration: const InputDecoration(
                        labelText: 'Size / variant',
                        hintText: 'e.g. 3 tier',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CategoryField(controller: _category, options: _categories),
                  ),
                ],
              ),
              const SectionLabel('Stock'),
              Text('Count stock in', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final u in StockUnit.values)
                    ChoiceChip(
                      label: Text(u.label),
                      selected: _unit == u,
                      onSelected: _unitLocked ? null : (_) => setState(() => _unit = u),
                    ),
                ],
              ),
              if (_unitLocked)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Unit can\'t be changed after purchases or sales are recorded.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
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
                      keyboardType: TextInputType.numberWithOptions(decimal: _unit.allowsDecimal),
                      decoration: InputDecoration(
                        labelText: 'Opening stock',
                        hintText: '0',
                        suffixText: _unit.short,
                        helperText: 'Already in shop',
                      ),
                      validator: _qtyValidator,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lowStock,
                      keyboardType: TextInputType.numberWithOptions(decimal: _unit.allowsDecimal),
                      decoration: InputDecoration(
                        labelText: 'Low stock alert',
                        hintText: 'Optional',
                        suffixText: _unit.short,
                        helperText: 'Warn at or below',
                      ),
                      validator: _qtyValidator,
                    ),
                  ),
                ],
              ),
              const SectionLabel('Price'),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Selling price',
                  hintText: 'Optional',
                  prefixText: '₹ ',
                  suffixText: 'per ${_unit.key}',
                  helperText: 'Filled in automatically when you make a sale',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  return Money.parse(v) == null ? 'Enter a valid amount' : null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_editing ? 'Save changes' : 'Add product'),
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
        return widget.options
            .where((o) => o.toLowerCase().contains(q) && o.toLowerCase() != q);
      },
      fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextFormField(
        controller: ctrl,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Category', hintText: 'e.g. Tiffin'),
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
                  ListTile(dense: true, title: Text(o), onTap: () => onSelected(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
