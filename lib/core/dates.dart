import 'package:intl/intl.dart';

/// Transaction dates are stored as 'yyyy-MM-dd' text (no time part), which
/// sorts correctly and avoids timezone surprises.
class Dates {
  Dates._();

  static final DateFormat _store = DateFormat('yyyy-MM-dd');
  static final DateFormat _display = DateFormat('d MMM yyyy');
  static final DateFormat _displayShort = DateFormat('d MMM');

  static String toStore(DateTime d) => _store.format(d);

  static DateTime fromStore(String s) => _store.parseStrict(s);

  static String today() => toStore(DateTime.now());

  static String display(String stored) => _display.format(fromStore(stored));

  /// "Today", "Yesterday", "12 Dec" (this year) or "12 Dec 2025".
  static String friendly(String stored) {
    final d = fromStore(stored);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (d.year == now.year) return _displayShort.format(d);
    return _display.format(d);
  }
}

/// An inclusive date range used for filtering history lists.
class DateRange {
  const DateRange(this.from, this.to, this.label);

  final String? from; // null = no lower bound
  final String? to; // null = no upper bound
  final String label;

  static const all = DateRange(null, null, 'All time');

  static DateRange today() {
    final t = Dates.today();
    return DateRange(t, t, 'Today');
  }

  static DateRange last7Days() {
    final now = DateTime.now();
    return DateRange(
      Dates.toStore(now.subtract(const Duration(days: 6))),
      Dates.toStore(now),
      'Last 7 days',
    );
  }

  static DateRange thisMonth() {
    final now = DateTime.now();
    return DateRange(
      Dates.toStore(DateTime(now.year, now.month, 1)),
      Dates.toStore(now),
      'This month',
    );
  }

  bool contains(String date) =>
      (from == null || date.compareTo(from!) >= 0) &&
      (to == null || date.compareTo(to!) <= 0);
}
