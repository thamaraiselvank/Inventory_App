import 'package:intl/intl.dart';

/// Money is stored as whole paise (int) so totals are always exact.
class Money {
  Money._();

  static final NumberFormat _withDecimals = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// Formats paise as rupees, e.g. 18050 -> "₹180.50", 18000 -> "₹180".
  static String format(int paise) {
    if (paise % 100 == 0) return _whole.format(paise ~/ 100);
    return _withDecimals.format(paise / 100);
  }

  /// Short form for chart axes, in Indian units: ₹950, ₹12.5k, ₹3.2L, ₹1.1Cr.
  static String compact(int paise) {
    final r = paise / 100;
    String trim(double v) {
      final s = v.toStringAsFixed(v >= 100 ? 0 : 1);
      return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
    }

    if (r < 1000) return '₹${r.round()}';
    if (r < 100000) return '₹${trim(r / 1000)}k';
    if (r < 10000000) return '₹${trim(r / 100000)}L';
    return '₹${trim(r / 10000000)}Cr';
  }

  /// Plain number for text fields, e.g. 18050 -> "180.50", 18000 -> "180".
  static String toInput(int paise) {
    final sign = paise < 0 ? '-' : '';
    final abs = paise.abs();
    final rupees = abs ~/ 100;
    final rest = abs % 100;
    if (rest == 0) return '$sign$rupees';
    return '$sign$rupees.${rest.toString().padLeft(2, '0')}';
  }

  /// Parses user input like "180", "180.5", "1,800.50" into paise.
  /// Returns null for empty or invalid input, or more than 2 decimals.
  static int? parse(String input) {
    final text = input.trim().replaceAll(',', '').replaceAll('₹', '');
    if (text.isEmpty) return null;
    final match = RegExp(r'^(\d+)(?:\.(\d{0,2}))?$').firstMatch(text);
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final frac = (match.group(2) ?? '').padRight(2, '0');
    return rupees * 100 + int.parse(frac);
  }

  /// Multiplies a price in paise by a quantity in milli-units, rounding to
  /// the nearest paisa. e.g. ₹180/kg x 2.500 kg = ₹450.
  static int times(int paise, int milli) {
    final product = paise * milli;
    return (product + (product >= 0 ? 500 : -500)) ~/ 1000;
  }
}
