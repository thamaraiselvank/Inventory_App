import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/save_bar.dart';
import '../more/language_picker.dart';
import '../more/backup_screen.dart';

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
  late final TextEditingController _nameTa;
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
    _nameTa = TextEditingController(text: shop?.nameTa);
    _owner = TextEditingController(text: shop?.ownerName);
    _phone = TextEditingController(text: shop?.phone);
    _address = TextEditingController(text: shop?.address);
    _gst = TextEditingController(text: shop?.gstNo);
  }

  @override
  void dispose() {
    for (final c in [_name, _nameTa, _owner, _phone, _address, _gst]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AppStore>().saveShop(
        Shop(
          name: _name.text,
          nameTa: _nameTa.text,
          ownerName: _owner.text,
          phone: _phone.text,
          address: _address.text,
          gstNo: _gst.text,
        ),
      );
      if (!mounted) return;
      if (!widget.firstRun) {
        Navigator.pop(context);
        showMessage(context, context.l10n.shopDetailsSaved);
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
    final l = context.l10n;
    return Scaffold(
      bottomNavigationBar: BottomActionBar(
        label: widget.firstRun ? l.startUsingApp : l.save,
        onPressed: _saving ? null : _save,
      ),
      appBar: widget.firstRun ? null : AppBar(title: Text(l.shopDetails)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              if (widget.firstRun) ...[
                const Align(
                  alignment: Alignment.centerRight,
                  child: LanguagePicker(compact: true),
                ),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset('assets/images/app_icon.png', width: 88, height: 88),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.appTitle,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  l.welcome,
                  style: text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l.welcomeHint,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
              TextFormField(
                controller: _name,
                autofocus: widget.firstRun,
                textCapitalization: TextCapitalization.words,
                // Enter starts a new line, so a long name can be split.
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.shopNameRequired,
                  prefixIcon: const Icon(Icons.storefront_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.errEnterShopName : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameTa,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.shopNameTamil,
                  helperText: l.shopNameTamilHelper,
                  prefixIcon: const Icon(Icons.translate),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _owner,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l.ownerName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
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
                controller: _gst,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l.gstNumber,
                  prefixIcon: const Icon(Icons.receipt_long_outlined),
                ),
              ),
              if (widget.firstRun) ...[
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: _saving ? null : () => restoreFromFile(context),
                  icon: const Icon(Icons.settings_backup_restore),
                  label: Text(l.restoreOnNewPhone),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
