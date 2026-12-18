import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../adjustments/adjustments_screen.dart';
import '../setup/shop_form_screen.dart';
import '../suppliers/suppliers_screen.dart';
import '../widgets/common.dart';
import 'app_lock_screen.dart';
import 'backup_screen.dart';
import 'language_picker.dart';

/// "More" tab: settings and secondary screens.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabMore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionLabel(l.shop),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(store.shop?.oneLineName ?? l.shop),
              subtitle: Text(l.shopDetails),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopFormScreen()),
              ),
            ),
          ),
          SectionLabel(l.manage),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(l.suppliers),
                  subtitle: Text(l.suppliersHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SuppliersScreen()),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l.backupRestore),
                  subtitle: Text(l.backupRestoreHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BackupScreen()),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: Text(l.stockAdjustments),
                  subtitle: Text(l.adjustmentsHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdjustmentsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SectionLabel(l.security),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(store.lockEnabled ? Icons.lock_outline : Icons.lock_open_outlined),
              title: Text(l.appLock),
              subtitle: Text(store.lockEnabled ? l.appLockOnHint : l.appLockOffHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AppLockScreen()),
              ),
            ),
          ),
          SectionLabel(l.language),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.languageHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(
                    width: double.infinity,
                    child: LanguagePicker(),
                  ),
                ],
              ),
            ),
          ),
          SectionLabel(l.appearance),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.theme),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(Icons.brightness_auto_outlined),
                          label: Text(l.themeSystem),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(Icons.light_mode_outlined),
                          label: Text(l.themeLight),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(Icons.dark_mode_outlined),
                          label: Text(l.themeDark),
                        ),
                      ],
                      selected: {store.themeMode},
                      onSelectionChanged: (s) => store.setThemeMode(s.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
