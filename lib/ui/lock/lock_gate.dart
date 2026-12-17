import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import 'lock_screen.dart';

/// Puts the lock screen over the whole app while it is locked, and locks
/// again when the app comes back after [grace] in the background. The grace
/// period lets the owner share a bill or pick a file without re-entering
/// the PIN. The app below keeps its place, so unlocking returns to it.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});

  @visibleForTesting
  static Duration grace = const Duration(minutes: 1);

  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt ??= DateTime.now(),
      onShow: _shown,
    );
  }

  void _shown() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null || DateTime.now().difference(hiddenAt) < LockGate.grace) return;
    final store = context.read<AppStore>();
    if (!store.lockEnabled) return;
    FocusManager.instance.primaryFocus?.unfocus();
    store.lock();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final locked = store.ready && store.locked;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: locked,
          child: TickerMode(enabled: !locked, child: widget.child),
        ),
        if (locked) const LockScreen(),
      ],
    );
  }
}
