import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';

/// First-run shop setup, also used later to edit shop details.
class ShopFormScreen extends StatefulWidget {
  const ShopFormScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<ShopFormScreen> createState() => _ShopFormScreenState();
}

class _ShopFormScreenState extends State<ShopFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _owner;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _gst;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final shop = context.read<AppStore>().shop;
    _name = TextEditingController(text: shop?.name);
    _owner = TextEditingController(text: shop?.ownerName);
    _phone = TextEditingController(text: shop?.phone);
    _address = TextEditingController(text: shop?.address);
    _gst = TextEditingController(text: shop?.gstNo);
  }

  @override
  void dispose() {
    for (final c in [_name, _owner, _phone, _address, _gst]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AppStore>().saveShop(Shop(
            name: _name.text,
            ownerName: _owner.text,
            phone: _phone.text,
            address: _address.text,
            gstNo: _gst.text,
          ));
      if (!mounted) return;
      if (!widget.firstRun) {
        Navigator.pop(context);
        showMessage(context, 'Shop details saved');
      }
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
      appBar: widget.firstRun ? null : AppBar(title: const Text('Shop details')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              if (widget.firstRun) ...[
                const SizedBox(height: 24),
                Icon(Icons.storefront_outlined, size: 56, color: scheme.primary),
                const SizedBox(height: 16),
                Text('Welcome!', style: text.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  'Let\'s set up your shop. You can change these details later.',
                  style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
              TextFormField(
                controller: _name,
                autofocus: widget.firstRun,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Shop name *',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter the shop name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _owner,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Owner name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _address,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gst,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'GST number',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(widget.firstRun ? 'Start using the app' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
