import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import 'models.dart';

/// Kind of entry in a product's history.
enum HistoryKind { purchase, sale, adjustment }

/// One dated stock movement of a product, with the stock after it.
class HistoryEntry {
  const HistoryEntry({
    required this.kind,
    required this.date,
    required this.qtyMilli,
    required this.refId,
    this.party,
    this.ratePaise,
    this.totalPaise,
    this.priceBasis,
    this.weightMilli,
    this.reason,
    this.balanceMilli = 0,
  });

  final HistoryKind kind;
  final String date;

  /// Signed: positive adds stock, negative removes it.
  final int qtyMilli;

  /// Purchase, sale or adjustment id.
  final int refId;

  /// Supplier (purchase) or customer (sale) name.
  final String? party;
  final int? ratePaise;
  final int? totalPaise;
  final PriceBasis? priceBasis;
  final int? weightMilli;
  final String? reason;

  /// Stock right after this entry (end-of-day order: stock in, then out).
  final int balanceMilli;

  HistoryEntry withBalance(int b) => HistoryEntry(
        kind: kind,
        date: date,
        qtyMilli: qtyMilli,
        refId: refId,
        party: party,
        ratePaise: ratePaise,
        totalPaise: totalPaise,
        priceBasis: priceBasis,
        weightMilli: weightMilli,
        reason: reason,
        balanceMilli: b,
      );
}

/// Purchase cost per stock unit on one purchase, for the price trend.
class PricePoint {
  const PricePoint(this.date, this.costPerUnitPaise, this.supplier);

  final String date;
  final int costPerUnitPaise;
  final String supplier;
}

/// The rate paid on a product's latest purchase, as written on the bill.
class LastPurchaseRate {
  const LastPurchaseRate({
    required this.date,
    required this.basis,
    required this.ratePaise,
    required this.costPerUnitPaise,
  });

  final String date;

  /// Whether [ratePaise] is per stock unit or per kg.
  final PriceBasis basis;
  final int ratePaise;

  /// Cost of one stock unit on that purchase (total ÷ quantity).
  final int costPerUnitPaise;
}

/// Summary numbers for one product.
class ProductStats {
  const ProductStats({
    required this.purchasedMilli,
    required this.purchasedPaise,
    required this.soldMilli,
    required this.soldPaise,
    this.lastPurchaseDate,
    this.lastPurchaseSupplier,
    this.lastPurchaseCostPaise,
    this.lastSaleDate,
  });

  final int purchasedMilli;
  final int purchasedPaise;
  final int soldMilli;
  final int soldPaise;
  final String? lastPurchaseDate;
  final String? lastPurchaseSupplier;

  /// Cost of one stock unit on the latest purchase.
  final int? lastPurchaseCostPaise;
  final String? lastSaleDate;

  /// Average cost of one stock unit over all purchases, or null if the
  /// product was never bought (only opening stock).
  int? get avgCostPaise =>
      purchasedMilli == 0 ? null : (purchasedPaise * 1000 / purchasedMilli).round();

  /// Average selling price of one unit, or null if never sold.
  int? get avgSalePaise => soldMilli == 0 ? null : (soldPaise * 1000 / soldMilli).round();
}

/// Read-only queries that explain a product's stock.
class InsightsRepository {
  InsightsRepository(this._db);

  final Database _db;

  /// Every purchase, sale and adjustment of [productId], newest first,
  /// each with the running stock after it.
  Future<List<HistoryEntry>> history(int productId) async {
    final product = await _db.query(
      'products',
      columns: ['opening_milli'],
      where: 'id = ?',
      whereArgs: [productId],
    );
    if (product.isEmpty) return const [];
    final opening = product.first['opening_milli'] as int;

    final purchases = await _db.rawQuery('''
      SELECT pu.id AS ref_id, pu.date, s.name AS party, pl.qty_milli, pl.rate_paise,
             pl.total_paise, pl.price_basis, pl.weight_milli, pl.id AS line_id
        FROM purchase_lines pl
        JOIN purchases pu ON pu.id = pl.purchase_id
        JOIN suppliers s ON s.id = pu.supplier_id
       WHERE pl.product_id = ?
    ''', [productId]);
    final sales = await _db.rawQuery('''
      SELECT sa.id AS ref_id, sa.date, sa.customer_name AS party, sl.qty_milli, sl.rate_paise,
             sl.total_paise, sl.id AS line_id
        FROM sale_lines sl JOIN sales sa ON sa.id = sl.sale_id
       WHERE sl.product_id = ?
    ''', [productId]);
    final adjustments = await _db.query(
      'adjustments',
      where: 'product_id = ?',
      whereArgs: [productId],
    );

    final entries = <(HistoryEntry, int)>[
      for (final r in purchases)
        (
          HistoryEntry(
            kind: HistoryKind.purchase,
            date: r['date'] as String,
            qtyMilli: r['qty_milli'] as int,
            refId: r['ref_id'] as int,
            party: r['party'] as String?,
            ratePaise: r['rate_paise'] as int,
            totalPaise: r['total_paise'] as int,
            priceBasis: PriceBasis.fromKey(r['price_basis'] as String),
            weightMilli: r['weight_milli'] as int?,
          ),
          r['line_id'] as int,
        ),
      for (final r in sales)
        (
          HistoryEntry(
            kind: HistoryKind.sale,
            date: r['date'] as String,
            qtyMilli: -(r['qty_milli'] as int),
            refId: r['ref_id'] as int,
            party: r['party'] as String?,
            ratePaise: r['rate_paise'] as int,
            totalPaise: r['total_paise'] as int,
          ),
          r['line_id'] as int,
        ),
      for (final r in adjustments)
        (
          HistoryEntry(
            kind: HistoryKind.adjustment,
            date: r['date'] as String,
            qtyMilli: r['qty_milli'] as int,
            refId: r['id'] as int,
            reason: r['reason'] as String,
          ),
          r['id'] as int,
        ),
    ];

    // Oldest first; within a day, stock coming in before stock going out
    // (same rule as the never-negative check), then by entry order.
    entries.sort((a, b) {
      final d = a.$1.date.compareTo(b.$1.date);
      if (d != 0) return d;
      final dir = (a.$1.qtyMilli < 0 ? 1 : 0).compareTo(b.$1.qtyMilli < 0 ? 1 : 0);
      if (dir != 0) return dir;
      return a.$2.compareTo(b.$2);
    });

    var balance = opening;
    final withBalance = <HistoryEntry>[];
    for (final (e, _) in entries) {
      balance += e.qtyMilli;
      withBalance.add(e.withBalance(balance));
    }
    return withBalance.reversed.toList();
  }

  Future<ProductStats> stats(int productId) async {
    final bought = await _db.rawQuery('''
      SELECT COALESCE(SUM(qty_milli), 0) AS qty, COALESCE(SUM(total_paise), 0) AS total
        FROM purchase_lines WHERE product_id = ?
    ''', [productId]);
    final sold = await _db.rawQuery('''
      SELECT COALESCE(SUM(sl.qty_milli), 0) AS qty, COALESCE(SUM(sl.total_paise), 0) AS total,
             MAX(sa.date) AS last_date
        FROM sale_lines sl JOIN sales sa ON sa.id = sl.sale_id
       WHERE sl.product_id = ?
    ''', [productId]);
    final last = await _db.rawQuery('''
      SELECT pu.date, s.name AS supplier, pl.qty_milli, pl.total_paise
        FROM purchase_lines pl
        JOIN purchases pu ON pu.id = pl.purchase_id
        JOIN suppliers s ON s.id = pu.supplier_id
       WHERE pl.product_id = ?
       ORDER BY pu.date DESC, pu.id DESC LIMIT 1
    ''', [productId]);
    final l = last.isEmpty ? null : last.first;
    return ProductStats(
      purchasedMilli: bought.first['qty'] as int,
      purchasedPaise: bought.first['total'] as int,
      soldMilli: sold.first['qty'] as int,
      soldPaise: sold.first['total'] as int,
      lastSaleDate: sold.first['last_date'] as String?,
      lastPurchaseDate: l?['date'] as String?,
      lastPurchaseSupplier: l?['supplier'] as String?,
      lastPurchaseCostPaise: l == null
          ? null
          : ((l['total_paise'] as int) * 1000 / (l['qty_milli'] as int)).round(),
    );
  }

  /// The latest purchase rate of [productId], or null if never bought.
  Future<LastPurchaseRate?> lastPurchaseRate(int productId) async {
    final rows = await _db.rawQuery('''
      SELECT pu.date, pl.price_basis, pl.rate_paise, pl.qty_milli, pl.total_paise
        FROM purchase_lines pl
        JOIN purchases pu ON pu.id = pl.purchase_id
       WHERE pl.product_id = ?
       ORDER BY pu.date DESC, pu.id DESC, pl.id DESC LIMIT 1
    ''', [productId]);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return LastPurchaseRate(
      date: r['date'] as String,
      basis: PriceBasis.fromKey(r['price_basis'] as String),
      ratePaise: r['rate_paise'] as int,
      costPerUnitPaise: ((r['total_paise'] as int) * 1000 / (r['qty_milli'] as int)).round(),
    );
  }

  /// Cost per unit of each purchase of a product, oldest first.
  Future<List<PricePoint>> priceTrend(int productId) async {
    final rows = await _db.rawQuery('''
      SELECT pu.date, s.name AS supplier, pl.qty_milli, pl.total_paise
        FROM purchase_lines pl
        JOIN purchases pu ON pu.id = pl.purchase_id
        JOIN suppliers s ON s.id = pu.supplier_id
       WHERE pl.product_id = ?
       ORDER BY pu.date, pu.id
    ''', [productId]);
    return rows
        .map((r) => PricePoint(
              r['date'] as String,
              ((r['total_paise'] as int) * 1000 / (r['qty_milli'] as int)).round(),
              r['supplier'] as String,
            ))
        .toList();
  }

  /// Totals for the dashboard: today's and this month's sales and purchases.
  Future<DashboardTotals> dashboard() async {
    final today = DateRange.today();
    final month = DateRange.thisMonth();
    Future<(int, int)> sales(DateRange r) async {
      final rows = await _db.rawQuery('''
        SELECT COUNT(DISTINCT sa.id) AS n, COALESCE(SUM(sl.total_paise), 0) AS total
          FROM sales sa JOIN sale_lines sl ON sl.sale_id = sa.id
         WHERE sa.date >= ? AND sa.date <= ?
      ''', [r.from, r.to]);
      return (rows.first['n'] as int, rows.first['total'] as int);
    }

    Future<int> purchases(DateRange r) async {
      final rows = await _db.rawQuery('''
        SELECT COALESCE(SUM(pl.total_paise), 0) AS total
          FROM purchases pu JOIN purchase_lines pl ON pl.purchase_id = pu.id
         WHERE pu.date >= ? AND pu.date <= ?
      ''', [r.from, r.to]);
      return rows.first['total'] as int;
    }

    final t = await sales(today);
    final m = await sales(month);
    return DashboardTotals(
      todaySalesPaise: t.$2,
      todayBills: t.$1,
      monthSalesPaise: m.$2,
      monthPurchasesPaise: await purchases(month),
    );
  }
}

class DashboardTotals {
  const DashboardTotals({
    required this.todaySalesPaise,
    required this.todayBills,
    required this.monthSalesPaise,
    required this.monthPurchasesPaise,
  });

  final int todaySalesPaise;
  final int todayBills;
  final int monthSalesPaise;
  final int monthPurchasesPaise;
}
