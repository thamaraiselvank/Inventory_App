import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Transaction dates are stored as 'yyyy-MM-dd' text (no time part), which
/// sorts correctly and avoids timezone surprises.
class Dates {
  Dates._();

  static final DateFormat _store = DateFormat('yyyy-MM-dd');

  static String toStore(DateTime d) => _store.format(d);

  static DateTime fromStore(String s) => _store.parseStrict(s);

  static String today() => toStore(DateTime.now());

  /// Formats [d] with [pattern] in the language of [l]. English uses the
  /// built-in 'en_US' data, which needs no loading.
  static String format(DateTime d, String pattern, AppLocalizations l) =>
      DateFormat(
        pattern,
        l.localeName == 'en' ? 'en_US' : l.localeName,
      ).format(d);

  /// "12 Dec 2025".
  static String display(String stored, AppLocalizations l) =>
      format(fromStore(stored), 'd MMM yyyy', l);

  /// "Today", "Yesterday", "12 Dec" (this year) or "12 Dec 2025".
  static String friendly(String stored, AppLocalizations l) {
    final d = fromStore(stored);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return l.today;
    if (diff == 1) return l.yesterday;
    if (d.year == now.year) return format(d, 'd MMM', l);
    return display(stored, l);
  }
}

enum DateRangeKind { all, today, last7Days, thisMonth, custom }

/// An inclusive date range used for filtering history lists.
class DateRange {
  const DateRange(this.from, this.to, [this.kind = DateRangeKind.custom]);

  final String? from; // null = no lower bound
  final String? to; // null = no upper bound
  final DateRangeKind kind;

  static const all = DateRange(null, null, DateRangeKind.all);

  static DateRange today() {
    final t = Dates.today();
    return DateRange(t, t, DateRangeKind.today);
  }

  static DateRange last7Days() {
    final now = DateTime.now();
    return DateRange(
      Dates.toStore(now.subtract(const Duration(days: 6))),
      Dates.toStore(now),
      DateRangeKind.last7Days,
    );
  }

  static DateRange thisMonth() {
    final now = DateTime.now();
    return DateRange(
      Dates.toStore(DateTime(now.year, now.month, 1)),
      Dates.toStore(now),
      DateRangeKind.thisMonth,
    );
  }

  String label(AppLocalizations l) => switch (kind) {
    DateRangeKind.all => l.rangeAll,
    DateRangeKind.today => l.today,
    DateRangeKind.last7Days => l.rangeLast7Days,
    DateRangeKind.thisMonth => l.rangeThisMonth,
    DateRangeKind.custom =>
      from == to
          ? Dates.friendly(from!, l)
          : '${Dates.friendly(from!, l)} – ${Dates.friendly(to!, l)}',
  };

  /// Same period, for showing which option is selected.
  bool sameAs(DateRange other) =>
      kind == other.kind && from == other.from && to == other.to;

  bool contains(String date) =>
      (from == null || date.compareTo(from!) >= 0) &&
      (to == null || date.compareTo(to!) <= 0);
}
