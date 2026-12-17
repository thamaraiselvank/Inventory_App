import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../stock/product_form_screen.dart';
import '../stock/stock_widgets.dart';
import '../suppliers/supplier_form_screen.dart';
import 'common.dart';
import 'loader.dart';

/// A read-only field that opens a date picker. Value is a stored date string.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: Dates.fromStore(value),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) onChanged(Dates.toStore(picked));
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label ?? l.dateLabel,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          '${Dates.display(value, l)}  ·  ${Dates.friendly(value, l)}',
        ),
      ),
    );
  }
}

/// A tappable field showing a choice, like a dropdown.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.icon,
    this.errorText,
  });

  final String label;
  final String? value;
  final IconData? icon;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          errorText: errorText,
        ),
        child: value == null
            ? null
            : Text(
                value!,
                style: TextStyle(color: scheme.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
      ),
    );
  }
}

/// Full-screen product search. Returns the chosen [Product] (with stock).
class ProductPickerScreen extends StatefulWidget {
  const ProductPickerScreen({
    super.key,
    this.title,
    this.excludeIds = const {},
  });

  final String? title;

  /// Products already in the current bill, shown as "added".
  final Set<int> excludeIds;

  static Future<Product?> open(
    BuildContext context, {
    String? title,
    Set<int> excludeIds = const {},
  }) => Navigator.push<Product>(
    context,
    MaterialPageRoute(
      builder: (_) => ProductPickerScreen(title: title, excludeIds: excludeIds),
    ),
  );

  @override
  State<ProductPickerScreen> createState() => _ProductPickerScreenState();
}

class _ProductPickerScreenState extends State<ProductPickerScreen> {
  String _query = '';

  Future<void> _addNew() async {
    final store = context.read<AppStore>();
    final id = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          initialCode: _query.trim().isEmpty ? null : _query.trim(),
        ),
      ),
    );
    if (id == null || !mounted) return;
    final product = await store.products.get(id);
    if (mounted && product != null) Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l.chooseProduct)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: _AutofocusSearch(
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: Loader<List<Product>>(
              deps: [_query],
              load: () => store.products.list(query: _query),
              builder: (context, products) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Icon(
                        Icons.add_circle_outline,
                        color: scheme.primary,
                      ),
                      title: Text(
                        _query.trim().isEmpty
                            ? l.addNewProduct
                            : l.addNewProductNamed(_query.trim()),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: _addNew,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (products.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: EmptyState(
                        icon: Icons.search_off,
                        title: l.noMatchingProduct,
                      ),
                    ),
                  for (final p in products) ...[
                    ProductTile(
                      product: p,
                      trailing: widget.excludeIds.contains(p.id)
                          ? Tag(l.added, color: scheme.tertiary)
                          : null,
                      onTap: () => Navigator.pop(context, p),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AutofocusSearch extends StatelessWidget {
  const _AutofocusSearch({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: context.l10n.searchCodeOrName,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}

/// Bottom sheet to choose a supplier, with search and quick add.
Future<Supplier?> pickSupplier(BuildContext context) {
  return showModalBottomSheet<Supplier>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _SupplierPickerSheet(),
  );
}

class _SupplierPickerSheet extends StatefulWidget {
  const _SupplierPickerSheet();

  @override
  State<_SupplierPickerSheet> createState() => _SupplierPickerSheetState();
}

class _SupplierPickerSheetState extends State<_SupplierPickerSheet> {
  String _query = '';

  Future<void> _addNew() async {
    final store = context.read<AppStore>();
    final id = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => SupplierFormScreen(
          initialName: _query.trim().isEmpty ? null : _query.trim(),
        ),
      ),
    );
    if (id == null || !mounted) return;
    final s = await store.suppliers.get(id);
    if (mounted && s != null) Navigator.pop(context, s);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.chooseSupplier,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: l.searchSupplier,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Loader<List<Supplier>>(
                deps: [_query],
                load: () => store.suppliers.list(query: _query),
                builder: (context, suppliers) => ListView(
                  controller: scroll,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.add_circle_outline,
                        color: scheme.primary,
                      ),
                      title: Text(
                        _query.trim().isEmpty
                            ? l.addNewSupplier
                            : l.addNewSupplierNamed(_query.trim()),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: _addNew,
                    ),
                    const Divider(height: 1),
                    for (final s in suppliers)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          foregroundColor: scheme.onSecondaryContainer,
                          child: Text(s.name.characters.first.toUpperCase()),
                        ),
                        title: Text(s.name),
                        subtitle: s.phone == null ? null : Text(s.phone!),
                        onTap: () => Navigator.pop(context, s),
                      ),
                    if (suppliers.isEmpty && _query.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l.noMatchingSupplier)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip that opens a menu of date ranges (today, 7 days, month, custom).
class DateRangeChip extends StatelessWidget {
  const DateRangeChip({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DateRange value;
  final ValueChanged<DateRange> onChanged;

  Future<void> _open(BuildContext context) async {
    final l = context.l10n;
    final options = [
      DateRange.all,
      DateRange.today(),
      DateRange.last7Days(),
      DateRange.thisMonth(),
    ];
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in options)
              ListTile(
                title: Text(o.label(l)),
                trailing: o.sameAs(value) ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, o),
              ),
            ListTile(
              title: Text(l.rangeCustom),
              trailing: const Icon(Icons.date_range_outlined),
              onTap: () => Navigator.pop(ctx, 'custom'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice is DateRange) {
      onChanged(choice);
    } else if (choice == 'custom') {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
      );
      if (picked != null) {
        final from = Dates.toStore(picked.start);
        final to = Dates.toStore(picked.end);
        onChanged(DateRange(from, to));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: const Icon(Icons.calendar_month_outlined, size: 18),
      label: Text(value.label(context.l10n)),
      selected: value.from != null || value.to != null,
      showCheckmark: false,
      onSelected: (_) => _open(context),
    );
  }
}
