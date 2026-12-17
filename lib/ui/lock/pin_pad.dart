import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Checks an entered PIN: returns null if accepted, or a message to show.
typedef PinCheck = Future<String?> Function(String pin);

/// Four dots and a big number keypad. Calls [onDone] when 4 digits are in.
///
/// With [limitTries], 5 wrong PINs in a row pause the keypad for 30 seconds.
/// Uses no tooltips, so it works above the app's navigator (no Overlay).
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onDone,
    this.limitTries = true,
    this.extraKey,
  });

  static const length = 4;
  static const maxTries = 5;
  static const wait = Duration(seconds: 30);

  final String title;
  final PinCheck onDone;
  final bool limitTries;

  /// Shown in the empty bottom-left key, e.g. a fingerprint button.
  final Widget? extraKey;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  String? _error;
  bool _busy = false;
  int _fails = 0;
  DateTime? _waitUntil;
  Timer? _timer;

  bool get _waiting => _waitUntil != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _press(String digit) {
    if (_busy || _waiting || _pin.length >= PinPad.length) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == PinPad.length) _submit();
  }

  void _erase() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    _busy = true;
    final error = await widget.onDone(_pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pin = '';
      _error = error;
      if (error == null) {
        _fails = 0;
      } else if (widget.limitTries && ++_fails >= PinPad.maxTries) {
        _fails = 0;
        _waitUntil = DateTime.now().add(PinPad.wait);
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      }
    });
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (!DateTime.now().isBefore(_waitUntil!)) {
        _waitUntil = null;
        _error = null;
        _timer?.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final String? message;
    if (_waiting) {
      final left = _waitUntil!.difference(DateTime.now()).inMilliseconds;
      message = l.tooManyTries((left / 1000).ceil());
    } else {
      message = _error;
    }

    Widget key(String digit) => _Key(
          label: digit,
          onTap: _waiting ? null : () => _press(digit),
          child: Text(digit, style: theme.textTheme.headlineSmall),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Semantics(
          label: '${_pin.length} / ${PinPad.length}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < PinPad.length; i++)
                Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? scheme.primary : null,
                    border: Border.all(color: i < _pin.length ? scheme.primary : scheme.outline, width: 2),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: Center(
            child: message == null
                ? null
                : Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
                  ),
          ),
        ),
        for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9']])
          Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) key(d)]),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: _Key.size + 16, height: _Key.size + 12, child: Center(child: widget.extraKey)),
            key('0'),
            _Key(
              label: l.eraseDigit,
              onTap: _pin.isEmpty ? null : _erase,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap, required this.child});

  static const double size = 68;

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(dimension: size, child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}
