import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import 'app_exception.dart';
import 'models.dart';
import 'stock_ledger.dart';

/// Sales (stock going out). Saving one lowers stock automatically and is
/// refused if any item would take stock below zero.
class SaleRepository {
  SaleRepository(this._db);

  final Database _db;

  Future<void> _validate(DatabaseExecutor tx, Sale s) async {
    if (s.lines.isEmpty) throw AppException((t) => t.errAddItem);
    Dates.fromStore(s.date);
    final seen = <int>{};
    for (final l in s.lines) {
      final rows = await tx.query(
        'products',
        where: 'id = ?',
        whereArgs: [l.productId],
      );
      if (rows.isEmpty) throw AppException((t) => t.errProductGone);
      final product = Product.fromRow(rows.first);
      if (!seen.add(l.productId)) {
        throw AppException((t) => t.errAddedTwice(product.displayName));
      }
      if (l.qtyMilli <= 0) {
        throw AppException((t) => t.errEnterQtyFor(product.displayName));
      }
      if (!product.unit.allowsDecimal && l.qtyMilli % 1000 != 0) {
        throw AppException((t) => t.errWholeQty(product.displayName));
      }
      if (l.ratePaise < 0 || l.totalPaise < 0) {
        throw AppException((t) => t.errPriceNegative(product.displayName));
      }
    }
  }

  Future<void> _insertLines(
    DatabaseExecutor tx,
    int saleId,
    List<SaleLine> lines,
  ) async {
    for (final l in lines) {
      await tx.insert('sale_lines', l.toRow(saleId));
    }
  }

  Future<int> create(Sale s) => _db.transaction((tx) async {
    await _validate(tx, s);
    final now = DateTime.now().toIso8601String();
    final id = await tx.insert('sales', {
      ...s.toRow(),
      'created_at': now,
      'updated_at': now,
    });
    await _insertLines(tx, id, s.lines);
    await StockLedger.ensureNeverNegative(tx, s.lines.map((l) => l.productId));
    return id;
  });

  Future<void> update(Sale s) async {
    if (s.id == null) throw ArgumentError('Sale id is required for update');
    await _db.transaction((tx) async {
      await _validate(tx, s);
      final count = await tx.update(
        'sales',
        {...s.toRow(), 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [s.id],
      );
      if (count == 0) throw AppException((t) => t.errSaleNotFound);
      await tx.delete('sale_lines', where: 'sale_id = ?', whereArgs: [s.id]);
      await _insertLines(tx, s.id!, s.lines);
      // Moving a sale to an earlier date can also cause a shortfall.
      await StockLedger.ensureNeverNegative(
        tx,
        s.lines.map((l) => l.productId),
      );
    });
  }

  /// Deleting a sale returns its items to stock.
  Future<void> delete(int id) =>
      _db.delete('sales', where: 'id = ?', whereArgs: [id]);

  Future<Sale?> get(int id) async {
    final rows = await _db.query('sales', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final r = rows.first;
    final lines = await _db.rawQuery(
      '''
      SELECT sl.*, p.name || CASE WHEN p.size IS NULL THEN '' ELSE ' (' || p.size || ')' END AS product_name,
             p.code AS product_code, p.item_no AS product_item_no, p.unit AS product_unit
        FROM sale_lines sl JOIN products p ON p.id = sl.product_id
       WHERE sl.sale_id = ?
       ORDER BY sl.id
    ''',
      [id],
    );
    return Sale(
      id: r['id'] as int,
      date: r['date'] as String,
      customerName: r['customer_name'] as String?,
      customerPhone: r['customer_phone'] as String?,
      billNo: r['bill_no'] as String?,
      notes: r['notes'] as String?,
      lines: lines.map(SaleLine.fromRow).toList(),
    );
  }

  /// Sales history, newest first.
  Future<List<SaleSummary>> list({
    DateRange range = DateRange.all,
    int? productId,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (range.from != null) {
      where.add('s.date >= ?');
      args.add(range.from);
    }
    if (range.to != null) {
      where.add('s.date <= ?');
      args.add(range.to);
    }
    if (productId != null) {
      where.add(
        'EXISTS(SELECT 1 FROM sale_lines x WHERE x.sale_id = s.id AND x.product_id = ?)',
      );
      args.add(productId);
    }
    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery('''
      SELECT s.id, s.date, s.customer_name, s.bill_no,
             COUNT(sl.id) AS item_count,
             COALESCE(SUM(sl.total_paise), 0) AS total_paise,
             GROUP_CONCAT(p.name, ', ') AS items
        FROM sales s
        LEFT JOIN sale_lines sl ON sl.sale_id = s.id
        LEFT JOIN products p ON p.id = sl.product_id
        $whereSql
       GROUP BY s.id
       ORDER BY s.date DESC, s.id DESC
    ''', args);
    return rows
        .map(
          (r) => SaleSummary(
            id: r['id'] as int,
            date: r['date'] as String,
            customerName: r['customer_name'] as String?,
            billNo: r['bill_no'] as String?,
            itemCount: r['item_count'] as int,
            totalPaise: r['total_paise'] as int,
            itemsPreview: (r['items'] as String?) ?? '',
          ),
        )
        .toList();
  }
}
