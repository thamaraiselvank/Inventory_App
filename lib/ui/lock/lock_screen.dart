import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import 'pin_pad.dart';

/// Covers the app until the PIN (or fingerprint) is given.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String? _note;

  @override
  void initState() {
    super.initState();
    // Offer the fingerprint straight away when it is turned on.
    if (context.read<AppStore>().fingerprintUnlock) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fingerprint();
      });
    }
  }

  Future<void> _fingerprint() =>
      context.read<AppStore>().unlockWithPhone(context.l10n.unlockReason, biometricOnly: true);

  Future<void> _forgot() async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    if (!await store.biometrics.phoneLockAvailable()) {
      if (mounted) setState(() => _note = l.phoneLockNotSetUp);
      return;
    }
    await store.unlockWithPhone(l.unlockReason, biometricOnly: false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 40, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  store.shop?.oneLineName ?? l.appTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                PinPad(
                  title: l.enterPin,
                  onDone: (pin) async => store.unlockWithPin(pin) ? null : l.wrongPin,
                  extraKey: store.fingerprintUnlock
                      ? Semantics(
                          button: true,
                          label: l.useFingerprint,
                          excludeSemantics: true,
                          child: IconButton(
                            iconSize: 32,
                            onPressed: _fingerprint,
                            icon: const Icon(Icons.fingerprint),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: _forgot, child: Text(l.forgotPin)),
                if (_note != null)
                  Text(_note!, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
