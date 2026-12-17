import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../lock/pin_pages.dart';
import '../widgets/common.dart';

/// Turn the PIN lock on or off, change the PIN, and allow fingerprint unlock.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  late final Future<bool> _hasFingerprint = context.read<AppStore>().biometrics.available();

  Future<void> _toggle(bool on) async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    if (on) {
      final pin = await chooseNewPin(context);
      if (pin == null) return;
      await store.setPin(pin);
      if (mounted) showMessage(context, l.appLockTurnedOn);
    } else {
      if (!await confirmCurrentPin(context)) return;
      await store.turnOffLock();
      if (mounted) showMessage(context, l.appLockTurnedOff);
    }
  }

  Future<void> _changePin() async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    if (!await confirmCurrentPin(context)) return;
    if (!mounted) return;
    final pin = await chooseNewPin(context);
    if (pin == null) return;
    await store.setPin(pin);
    if (mounted) showMessage(context, l.pinChanged);
  }

  Future<void> _fingerprint(bool on) async {
    final store = context.read<AppStore>();
    // Check the fingerprint works before relying on it.
    if (on && !await store.biometrics.authenticate(context.l10n.unlockReason, biometricOnly: true)) return;
    await store.setFingerprintUnlock(on);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.appLock)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.lock_outline),
                  title: Text(l.lockWithPin),
                  subtitle: Text(l.lockWithPinHint),
                  value: store.lockEnabled,
                  onChanged: _toggle,
                ),
                if (store.lockEnabled) ...[
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.password),
                    title: Text(l.changePin),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _changePin,
                  ),
                  const Divider(height: 1, indent: 56),
                  FutureBuilder<bool>(
                    future: _hasFingerprint,
                    builder: (context, snap) {
                      final available = snap.data ?? false;
                      return SwitchListTile(
                        secondary: const Icon(Icons.fingerprint),
                        title: Text(l.unlockWithFingerprint),
                        subtitle: Text(available ? l.fingerprintHint : l.fingerprintNotSetUp),
                        value: store.fingerprintUnlock,
                        onChanged: available || store.fingerprintUnlock ? _fingerprint : null,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          if (store.lockEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: Text(l.forgotPinHint, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}
