import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import '../core/money.dart';
import 'models.dart';
import 'stock_ledger.dart';

/// Bought, sold and profit figures for one product in a date range.
class ProductReportRow {
  const ProductReportRow({
    required this.product,
    required this.boughtMilli,
    required this.boughtPaise,
    required this.soldMilli,
    required this.soldPaise,
    required this.avgCostPaise,
  });

  /// Includes current stock in [Product.stockMilli].
  final Product product;
  final int boughtMilli;
  final int boughtPaise;
  final int soldMilli;
  final int soldPaise;

  /// Average cost per unit over all purchases (not just this range), or
  /// null if the product was never bought.
  final int? avgCostPaise;

  /// Cost of the goods sold in the range, if the cost is known.
  int? get costOfSoldPaise => avgCostPaise == null ? null : Money.times(avgCostPaise!, soldMilli);

  /// Sales minus cost of goods sold, or null if the cost is unknown.
  int? get profitPaise => costOfSoldPaise == null ? null : soldPaise - costOfSoldPaise!;

  /// Current stock valued at average cost, or null if the cost is unknown.
  int? get stockValuePaise =>
      avgCostPaise == null || product.stockMilli <= 0 ? null : Money.times(avgCostPaise!, product.stockMilli);
}

/// Headline numbers for a date range.
class ReportSummary {
  const ReportSummary({
    required this.salesPaise,
    required this.billCount,
    required this.purchasesPaise,
    required this.purchaseCount,
    required this.profitPaise,
    required this.salesWithoutCostPaise,
    required this.stockValuePaise,
    required this.productsWithoutCost,
  });

  final int salesPaise;
  final int billCount;
  final int purchasesPaise;
  final int purchaseCount;

  /// Profit on items whose cost is known.
  final int profitPaise;

  /// Sales of items never bought through the app (cost unknown), left out
  /// of [profitPaise].
  final int salesWithoutCostPaise;

  /// Current stock at average cost (not tied to the date range).
  final int stockValuePaise;

  /// Products in stock whose cost is unknown, left out of [stockValuePaise].
  final int productsWithoutCost;
}

/// Sales total for one day or one month.
class SalesBucket {
  const SalesBucket(this.start, this.totalPaise, {required this.monthly});

  /// 'yyyy-MM-dd' of the day, or of the first day of the month.
  final String start;
  final int totalPaise;
  final bool monthly;
}

/// A product in stock that has not sold recently.
class SlowMover {
  const SlowMover(this.product, this.lastSoldDate, this.daysSinceSale);

  final Product product;
  final String? lastSoldDate;

  /// Null when it has never been sold.
  final int? daysSinceSale;
}

/// One sold item, for exports.
class SaleLineRow {
  const SaleLineRow({
    required this.date,
    required this.saleId,
    required this.billNo,
    required this.customer,
    required this.code,
    required this.product,
    required this.unit,
    required this.qtyMilli,
    required this.ratePaise,
    required this.totalPaise,
  });

  final String date;
  final int saleId;
  final String? billNo;
  final String? customer;
  final String code;
  final String product;
  final StockUnit unit;
  final int qtyMilli;
  final int ratePaise;
  final int totalPaise;
}

/// One bought item, for exports.
class PurchaseLineRow {
  const PurchaseLineRow({
    required this.date,
    required this.supplier,
    required this.billNo,
    required this.code,
    required this.product,
    required this.unit,
    required this.qtyMilli,
    required this.priceBasis,
    required this.weightMilli,
    required this.ratePaise,
    required this.totalPaise,
  });

  final String date;
  final String supplier;
  final String? billNo;
  final String code;
  final String product;
  final StockUnit unit;
  final int qtyMilli;
  final PriceBasis priceBasis;
  final int? weightMilli;
  final int ratePaise;
  final int totalPaise;
}

class SupplierTotal {
  const SupplierTotal(this.supplierId, this.name, this.purchaseCount, this.totalPaise);

  final int supplierId;
  final String name;
  final int purchaseCount;
  final int totalPaise;
}

/// Read-only reports over any date range.
class ReportRepository {
  ReportRepository(this._db);

  final Database _db;

  static String _from(DateRange r) => r.from ?? '0000-01-01';
  static String _to(DateRange r) => r.to ?? '9999-12-31';

  /// Every product (active, or with activity in the range) with its
  /// bought/sold figures in [range], sorted by sales value.
  Future<List<ProductReportRow>> products(DateRange range) async {
    final f = _from(range), t = _to(range);
    final rows = await _db.rawQuery('''
      SELECT * FROM (
        SELECT p.*, ${StockLedger.stockSql} AS stock_milli,
          (SELECT COALESCE(SUM(pl.qty_milli), 0) FROM purchase_lines pl JOIN purchases pu ON pu.id = pl.purchase_id
            WHERE pl.product_id = p.id AND pu.date BETWEEN ? AND ?) AS bought_milli,
          (SELECT COALESCE(SUM(pl.total_paise), 0) FROM purchase_lines pl JOIN purchases pu ON pu.id = pl.purchase_id
            WHERE pl.product_id = p.id AND pu.date BETWEEN ? AND ?) AS bought_paise,
          (SELECT COALESCE(SUM(sl.qty_milli), 0) FROM sale_lines sl JOIN sales sa ON sa.id = sl.sale_id
            WHERE sl.product_id = p.id AND sa.date BETWEEN ? AND ?) AS sold_milli,
          (SELECT COALESCE(SUM(sl.total_paise), 0) FROM sale_lines sl JOIN sales sa ON sa.id = sl.sale_id
            WHERE sl.product_id = p.id AND sa.date BETWEEN ? AND ?) AS sold_paise,
          (SELECT COALESCE(SUM(qty_milli), 0) FROM purchase_lines WHERE product_id = p.id) AS all_bought_milli,
          (SELECT COALESCE(SUM(total_paise), 0) FROM purchase_lines WHERE product_id = p.id) AS all_bought_paise
        FROM products p
      )
      WHERE active = 1 OR bought_milli > 0 OR sold_milli > 0
      ORDER BY sold_paise DESC, name_norm
    ''', [f, t, f, t, f, t, f, t]);
    return rows.map((r) {
      final allMilli = r['all_bought_milli'] as int;
      return ProductReportRow(
        product: Product.fromRow(r),
        boughtMilli: r['bought_milli'] as int,
        boughtPaise: r['bought_paise'] as int,
        soldMilli: r['sold_milli'] as int,
        soldPaise: r['sold_paise'] as int,
        avgCostPaise: allMilli == 0 ? null : ((r['all_bought_paise'] as int) * 1000 / allMilli).round(),
      );
    }).toList();
  }

  Future<ReportSummary> summary(DateRange range) async {
    final f = _from(range), t = _to(range);
    final sales = await _db.rawQuery('''
      SELECT COUNT(DISTINCT sa.id) AS n, COALESCE(SUM(sl.total_paise), 0) AS total
        FROM sales sa JOIN sale_lines sl ON sl.sale_id = sa.id
       WHERE sa.date BETWEEN ? AND ?
    ''', [f, t]);
    final purchases = await _db.rawQuery('''
      SELECT COUNT(DISTINCT pu.id) AS n, COALESCE(SUM(pl.total_paise), 0) AS total
        FROM purchases pu JOIN purchase_lines pl ON pl.purchase_id = pu.id
       WHERE pu.date BETWEEN ? AND ?
    ''', [f, t]);

    final rows = await products(range);
    var profit = 0, noCost = 0, stockValue = 0, withoutCost = 0;
    for (final r in rows) {
      if (r.profitPaise != null) {
        profit += r.profitPaise!;
      } else {
        noCost += r.soldPaise;
      }
      if (r.product.stockMilli > 0) {
        if (r.stockValuePaise != null) {
          stockValue += r.stockValuePaise!;
        } else {
          withoutCost++;
        }
      }
    }
    return ReportSummary(
      salesPaise: sales.first['total'] as int,
      billCount: sales.first['n'] as int,
      purchasesPaise: purchases.first['total'] as int,
      purchaseCount: purchases.first['n'] as int,
      profitPaise: profit,
      salesWithoutCostPaise: noCost,
      stockValuePaise: stockValue,
      productsWithoutCost: withoutCost,
    );
  }

  /// Sales per day (ranges up to 62 days) or per month (longer ranges),
  /// with empty days/months included as zero. "All time" starts at the
  /// first sale.
  Future<List<SalesBucket>> salesOverTime(DateRange range) async {
    var from = range.from;
    final to = range.to ?? Dates.today();
    if (from == null) {
      final first = await _db.rawQuery('SELECT MIN(date) AS d FROM sales');
      from = (first.first['d'] as String?) ?? to;
    }
    final start = Dates.fromStore(from);
    final end = Dates.fromStore(to);
    if (end.isBefore(start)) return const [];
    final monthly = end.difference(start).inDays > 62;

    final rows = await _db.rawQuery('''
      SELECT ${monthly ? "substr(sa.date, 1, 7) || '-01'" : 'sa.date'} AS bucket,
             SUM(sl.total_paise) AS total
        FROM sales sa JOIN sale_lines sl ON sl.sale_id = sa.id
       WHERE sa.date BETWEEN ? AND ?
       GROUP BY bucket
    ''', [from, to]);
    final totals = {for (final r in rows) r['bucket'] as String: r['total'] as int};

    final buckets = <SalesBucket>[];
    if (monthly) {
      var m = DateTime(start.year, start.month);
      while (!m.isAfter(end)) {
        final key = Dates.toStore(m);
        buckets.add(SalesBucket(key, totals[key] ?? 0, monthly: true));
        m = DateTime(m.year, m.month + 1);
      }
    } else {
      for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
        final key = Dates.toStore(d);
        buckets.add(SalesBucket(key, totals[key] ?? 0, monthly: false));
      }
    }
    return buckets;
  }

  /// Products in stock that have not been sold in the last [days] days
  /// (or never), longest-unsold first.
  Future<List<SlowMover>> slowMovers(int days) async {
    final cutoff = Dates.toStore(DateTime.now().subtract(Duration(days: days)));
    final rows = await _db.rawQuery('''
      SELECT * FROM (
        SELECT p.*, ${StockLedger.stockSql} AS stock_milli,
               (SELECT MAX(sa.date) FROM sale_lines sl JOIN sales sa ON sa.id = sl.sale_id
                 WHERE sl.product_id = p.id) AS last_sold
          FROM products p WHERE p.active = 1
      )
      WHERE stock_milli > 0 AND (last_sold IS NULL OR last_sold < ?)
      ORDER BY last_sold IS NOT NULL, last_sold, name_norm
    ''', [cutoff]);
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return rows.map((r) {
      final last = r['last_sold'] as String?;
      return SlowMover(
        Product.fromRow(r),
        last,
        last == null ? null : todayDate.difference(Dates.fromStore(last)).inDays,
      );
    }).toList();
  }

  static const _productLabel =
      "p.name || CASE WHEN p.size IS NULL THEN '' ELSE ' (' || p.size || ')' END";

  /// Every sold item in [range], oldest first.
  Future<List<SaleLineRow>> saleLines(DateRange range) async {
    final rows = await _db.rawQuery('''
      SELECT s.date, s.id AS sale_id, s.bill_no, s.customer_name, p.code, $_productLabel AS product,
             p.unit, sl.qty_milli, sl.rate_paise, sl.total_paise
        FROM sale_lines sl
        JOIN sales s ON s.id = sl.sale_id
        JOIN products p ON p.id = sl.product_id
       WHERE s.date BETWEEN ? AND ?
       ORDER BY s.date, s.id, sl.id
    ''', [_from(range), _to(range)]);
    return [
      for (final r in rows)
        SaleLineRow(
          date: r['date'] as String,
          saleId: r['sale_id'] as int,
          billNo: r['bill_no'] as String?,
          customer: r['customer_name'] as String?,
          code: r['code'] as String,
          product: r['product'] as String,
          unit: StockUnit.fromKey(r['unit'] as String),
          qtyMilli: r['qty_milli'] as int,
          ratePaise: r['rate_paise'] as int,
          totalPaise: r['total_paise'] as int,
        ),
    ];
  }

  /// Every bought item in [range], oldest first.
  Future<List<PurchaseLineRow>> purchaseLines(DateRange range) async {
    final rows = await _db.rawQuery('''
      SELECT pu.date, su.name AS supplier, pu.bill_no, p.code, $_productLabel AS product, p.unit,
             pl.qty_milli, pl.price_basis, pl.weight_milli, pl.rate_paise, pl.total_paise
        FROM purchase_lines pl
        JOIN purchases pu ON pu.id = pl.purchase_id
        JOIN suppliers su ON su.id = pu.supplier_id
        JOIN products p ON p.id = pl.product_id
       WHERE pu.date BETWEEN ? AND ?
       ORDER BY pu.date, pu.id, pl.id
    ''', [_from(range), _to(range)]);
    return [
      for (final r in rows)
        PurchaseLineRow(
          date: r['date'] as String,
          supplier: r['supplier'] as String,
          billNo: r['bill_no'] as String?,
          code: r['code'] as String,
          product: r['product'] as String,
          unit: StockUnit.fromKey(r['unit'] as String),
          qtyMilli: r['qty_milli'] as int,
          priceBasis: PriceBasis.fromKey(r['price_basis'] as String),
          weightMilli: r['weight_milli'] as int?,
          ratePaise: r['rate_paise'] as int,
          totalPaise: r['total_paise'] as int,
        ),
    ];
  }

  /// Purchase totals per supplier in [range], largest first.
  Future<List<SupplierTotal>> suppliers(DateRange range) async {
    final rows = await _db.rawQuery('''
      SELECT s.id, s.name, COUNT(DISTINCT pu.id) AS n, COALESCE(SUM(pl.total_paise), 0) AS total
        FROM purchases pu
        JOIN suppliers s ON s.id = pu.supplier_id
        JOIN purchase_lines pl ON pl.purchase_id = pu.id
       WHERE pu.date BETWEEN ? AND ?
       GROUP BY s.id
       ORDER BY total DESC
    ''', [_from(range), _to(range)]);
    return rows
        .map((r) => SupplierTotal(r['id'] as int, r['name'] as String, r['n'] as int, r['total'] as int))
        .toList();
  }
}
