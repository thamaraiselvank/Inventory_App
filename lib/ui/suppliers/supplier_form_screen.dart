import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/save_bar.dart';

/// Add or edit a supplier. Pops with the supplier id when saved.
class SupplierFormScreen extends StatefulWidget {
  const SupplierFormScreen({super.key, this.supplier, this.initialName});

  final Supplier? supplier;
  final String? initialName;

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  bool _saving = false;

  bool get _editing => widget.supplier != null;

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    _name = TextEditingController(text: s?.name ?? widget.initialName);
    _phone = TextEditingController(text: s?.phone);
    _address = TextEditingController(text: s?.address);
    _notes = TextEditingController(text: s?.notes);
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final store = context.read<AppStore>();
    final supplier = Supplier(
      id: widget.supplier?.id,
      name: _name.text,
      phone: _phone.text,
      address: _address.text,
      notes: _notes.text,
      active: widget.supplier?.active ?? true,
    );
    setState(() => _saving = true);
    try {
      int id;
      if (_editing) {
        await store.write(() => store.suppliers.update(supplier));
        id = supplier.id!;
      } else {
        id = await store.write(() => store.suppliers.insert(supplier));
      }
      if (!mounted) return;
      final l = context.l10n;
      Navigator.pop(context, id);
      showMessage(
        context,
        _editing ? l.supplierUpdated : l.nameAdded(supplier.name.trim()),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      bottomNavigationBar: BottomActionBar(
        label: _editing ? l.saveChanges : l.addSupplier,
        onPressed: _saving ? null : _save,
      ),
      appBar: AppBar(title: Text(_editing ? l.editSupplier : l.addSupplier)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              TextFormField(
                controller: _name,
                autofocus: !_editing,
                textCapitalization: TextCapitalization.words,
                // Enter starts a new line, so a long name can be split.
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.supplierNameRequired,
                  prefixIcon: const Icon(Icons.local_shipping_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l.errEnterSupplierName
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _address,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.address,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.notes,
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
