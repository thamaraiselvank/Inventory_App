import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import '../core/qty.dart';
import '../l10n/l10n.dart';
import 'app_exception.dart';
import 'models.dart';

/// The single place where stock is calculated and validated.
///
/// Stock = opening stock + purchased - sold + adjustments.
/// Nothing ever writes a stock number directly; it's always derived.
class StockLedger {
  StockLedger._();

  /// SQL expression giving the current stock (milli) of product alias `p`.
  static const String stockSql = '''
    (p.opening_milli
      + COALESCE((SELECT SUM(qty_milli) FROM purchase_lines WHERE product_id = p.id), 0)
      - COALESCE((SELECT SUM(qty_milli) FROM sale_lines WHERE product_id = p.id), 0)
      + COALESCE((SELECT SUM(qty_milli) FROM adjustments WHERE product_id = p.id), 0))''';

  static Future<int> stockOf(DatabaseExecutor db, int productId) async {
    final rows = await db.rawQuery(
      'SELECT $stockSql AS stock FROM products p WHERE p.id = ?',
      [productId],
    );
    if (rows.isEmpty) throw AppException((t) => t.errProductNotFound);
    return rows.first['stock'] as int;
  }

  /// Throws if, for any of [productIds], the stock would be negative at the
  /// end of any day. Run this inside the same transaction as a change, so a
  /// failure rolls the change back.
  ///
  /// Checking end-of-day balances means a purchase and a sale entered on
  /// the same day never conflict because of the order they were typed in.
  static Future<void> ensureNeverNegative(
    DatabaseExecutor db,
    Iterable<int> productIds,
  ) async {
    for (final id in productIds.toSet()) {
      final product = await db.query(
        'products',
        columns: ['opening_milli', 'name', 'size', 'unit'],
        where: 'id = ?',
        whereArgs: [id],
      );
      if (product.isEmpty) continue;
      final opening = product.first['opening_milli'] as int;

      final days = await db.rawQuery(
        '''
        SELECT date, SUM(delta) AS net FROM (
          SELECT pu.date AS date, pl.qty_milli AS delta
            FROM purchase_lines pl JOIN purchases pu ON pu.id = pl.purchase_id
           WHERE pl.product_id = ?
          UNION ALL
          SELECT s.date, -sl.qty_milli
            FROM sale_lines sl JOIN sales s ON s.id = sl.sale_id
           WHERE sl.product_id = ?
          UNION ALL
          SELECT date, qty_milli FROM adjustments WHERE product_id = ?
        ) GROUP BY date ORDER BY date
      ''',
        [id, id, id],
      );

      var balance = opening;
      for (final d in days) {
        balance += d['net'] as int;
        if (balance < 0) {
          final name = product.first['name'] as String;
          final size = product.first['size'] as String?;
          final label = size == null ? name : '$name ($size)';
          final unit = product.first['unit'] as String;
          final date = d['date'] as String;
          throw AppException(
            // Placeholders are passed in alphabetical order: date, product, qty.
            (t) => t.errNotEnoughStock(
              Dates.display(date, t),
              label,
              t.qtyWithUnit(Qty.format(balance), StockUnit.fromKey(unit)),
            ),
          );
        }
      }
    }
  }
}
