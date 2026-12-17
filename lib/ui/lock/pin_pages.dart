import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import 'pin_pad.dart';

/// Asks for the current PIN. True if it was given correctly.
Future<bool> confirmCurrentPin(BuildContext context) async {
  final store = context.read<AppStore>();
  final ok = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (context) => _PinPage(
        child: PinPad(
          title: context.l10n.enterCurrentPin,
          onDone: (pin) async {
            if (!store.checkPin(pin)) return context.l10n.wrongPin;
            Navigator.pop(context, true);
            return null;
          },
        ),
      ),
    ),
  );
  return ok ?? false;
}

/// Asks for a new PIN twice. Returns it, or null if the owner backed out.
Future<String?> chooseNewPin(BuildContext context) =>
    Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const _NewPinPage()));

class _NewPinPage extends StatefulWidget {
  const _NewPinPage();

  @override
  State<_NewPinPage> createState() => _NewPinPageState();
}

class _NewPinPageState extends State<_NewPinPage> {
  String? _first;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _PinPage(
      child: PinPad(
        title: _first == null ? l.chooseNewPin : l.confirmNewPin,
        limitTries: false,
        onDone: (pin) async {
          if (_first == null) {
            setState(() => _first = pin);
            return null;
          }
          if (pin == _first) {
            Navigator.pop(context, pin);
            return null;
          }
          setState(() => _first = null);
          return l.pinMismatch;
        },
      ),
    );
  }
}

class _PinPage extends StatelessWidget {
  const _PinPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.appLock)),
      body: Center(
        child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: child),
      ),
    );
  }
}
