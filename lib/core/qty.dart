/// Quantities are stored as integer thousandths ("milli-units") so that
/// weights like 2.5 kg are exact and whole pieces stay whole.
class Qty {
  Qty._();

  static const int scale = 1000;

  static int fromWhole(int whole) => whole * scale;

  /// Formats 2500 -> "2.5", 20000 -> "20".
  static String format(int milli) {
    final sign = milli < 0 ? '-' : '';
    final abs = milli.abs();
    final whole = abs ~/ scale;
    final rest = abs % scale;
    if (rest == 0) return '$sign$whole';
    var frac = rest.toString().padLeft(3, '0');
    frac = frac.replaceFirst(RegExp(r'0+$'), '');
    return '$sign$whole.$frac';
  }

  /// Parses "20", "2.5", "0.250" into milli-units. When [allowDecimal] is
  /// false only whole numbers are accepted. Returns null when invalid.
  static int? parse(String input, {bool allowDecimal = true}) {
    final text = input.trim().replaceAll(',', '');
    if (text.isEmpty) return null;
    final pattern = allowDecimal ? r'^(\d+)(?:\.(\d{0,3}))?$' : r'^(\d+)$';
    final match = RegExp(pattern).firstMatch(text);
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final frac = (match.group(2) ?? '').padRight(3, '0');
    return whole * scale + (frac.isEmpty ? 0 : int.parse(frac));
  }
}
