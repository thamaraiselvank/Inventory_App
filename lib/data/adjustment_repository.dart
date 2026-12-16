import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import 'app_exception.dart';
import 'models.dart';
import 'stock_ledger.dart';

/// Stock adjustments for damage, loss, returns or count corrections.
class AdjustmentRepository {
  AdjustmentRepository(this._db);

  final Database _db;

  Future<int> create(Adjustment a) => _db.transaction((tx) async {
        if (a.qtyMilli == 0) throw const AppException('Enter a quantity.');
        if (a.reason.trim().isEmpty) throw const AppException('Please choose a reason.');
        Dates.fromStore(a.date);
        final rows = await tx.query('products', where: 'id = ?', whereArgs: [a.productId]);
        if (rows.isEmpty) throw const AppException('Please choose a product.');
        final product = Product.fromRow(rows.first);
        if (!product.unit.allowsDecimal && a.qtyMilli % 1000 != 0) {
          throw AppException('Quantity of ${product.displayName} must be a whole number.');
        }
        final id = await tx.insert('adjustments', {
          ...a.toRow(),
          'created_at': DateTime.now().toIso8601String(),
        });
        await StockLedger.ensureNeverNegative(tx, [a.productId]);
        return id;
      });

  Future<void> delete(int id) => _db.transaction((tx) async {
        final rows = await tx.query('adjustments', where: 'id = ?', whereArgs: [id]);
        if (rows.isEmpty) return;
        await tx.delete('adjustments', where: 'id = ?', whereArgs: [id]);
        await StockLedger.ensureNeverNegative(tx, [rows.first['product_id'] as int]);
      });

  Future<List<Adjustment>> list({int? productId, DateRange range = DateRange.all}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (productId != null) {
      where.add('a.product_id = ?');
      args.add(productId);
    }
    if (range.from != null) {
      where.add('a.date >= ?');
      args.add(range.from);
    }
    if (range.to != null) {
      where.add('a.date <= ?');
      args.add(range.to);
    }
    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery('''
      SELECT a.*, p.name || CASE WHEN p.size IS NULL THEN '' ELSE ' (' || p.size || ')' END AS product_name,
             p.code AS product_code, p.unit AS product_unit
        FROM adjustments a JOIN products p ON p.id = a.product_id
        $whereSql
       ORDER BY a.date DESC, a.id DESC
    ''', args);
    return rows.map(Adjustment.fromRow).toList();
  }
}
