import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import '../core/money.dart';
import 'app_exception.dart';
import 'models.dart';
import 'stock_ledger.dart';

/// Purchases (stock coming in). Saving one raises stock automatically,
/// because stock is derived from purchase lines.
class PurchaseRepository {
  PurchaseRepository(this._db);

  final Database _db;

  Future<void> _validate(DatabaseExecutor tx, Purchase p) async {
    if (p.lines.isEmpty) throw const AppException('Add at least one item.');
    final supplier = await tx.query('suppliers', where: 'id = ?', whereArgs: [p.supplierId]);
    if (supplier.isEmpty) throw const AppException('Please choose a supplier.');
    Dates.fromStore(p.date); // throws on a malformed date
    for (final l in p.lines) {
      final rows = await tx.query('products', where: 'id = ?', whereArgs: [l.productId]);
      if (rows.isEmpty) throw const AppException('A product in this purchase no longer exists.');
      final product = Product.fromRow(rows.first);
      if (l.qtyMilli <= 0) {
        throw AppException('Enter a quantity for ${product.displayName}.');
      }
      if (!product.unit.allowsDecimal && l.qtyMilli % 1000 != 0) {
        throw AppException('Quantity of ${product.displayName} must be a whole number.');
      }
      if (l.priceBasis == PriceBasis.kg && (l.weightMilli == null || l.weightMilli! <= 0)) {
        throw AppException('Enter the weight in kg for ${product.displayName}.');
      }
      if (l.ratePaise < 0 || l.totalPaise < 0) {
        throw AppException('Price of ${product.displayName} cannot be negative.');
      }
    }
  }

  Future<void> _insertLines(DatabaseExecutor tx, int purchaseId, List<PurchaseLine> lines) async {
    for (final l in lines) {
      await tx.insert('purchase_lines', l.toRow(purchaseId));
    }
  }

  Future<int> create(Purchase p) => _db.transaction((tx) async {
        await _validate(tx, p);
        final now = DateTime.now().toIso8601String();
        final id = await tx.insert('purchases', {...p.toRow(), 'created_at': now, 'updated_at': now});
        await _insertLines(tx, id, p.lines);
        return id;
      });

  /// Replaces a purchase and its lines. Fails (and changes nothing) if the
  /// edit would make any product's stock negative on any day.
  Future<void> update(Purchase p) async {
    if (p.id == null) throw ArgumentError('Purchase id is required for update');
    await _db.transaction((tx) async {
      await _validate(tx, p);
      final oldProducts = await _productIds(tx, p.id!);
      final count = await tx.update(
        'purchases',
        {...p.toRow(), 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [p.id],
      );
      if (count == 0) throw const AppException('Purchase not found.');
      await tx.delete('purchase_lines', where: 'purchase_id = ?', whereArgs: [p.id]);
      await _insertLines(tx, p.id!, p.lines);
      await StockLedger.ensureNeverNegative(
        tx,
        {...oldProducts, ...p.lines.map((l) => l.productId)},
      );
    });
  }

  Future<void> delete(int id) => _db.transaction((tx) async {
        final products = await _productIds(tx, id);
        await tx.delete('purchases', where: 'id = ?', whereArgs: [id]);
        try {
          await StockLedger.ensureNeverNegative(tx, products);
        } on AppException catch (e) {
          throw AppException(
            'This purchase can\'t be deleted because some of its stock was already sold. '
            '${e.message}',
          );
        }
      });

  Future<List<int>> _productIds(DatabaseExecutor tx, int purchaseId) async {
    final rows = await tx.query(
      'purchase_lines',
      columns: ['product_id'],
      where: 'purchase_id = ?',
      whereArgs: [purchaseId],
    );
    return rows.map((r) => r['product_id'] as int).toList();
  }

  Future<Purchase?> get(int id) async {
    final rows = await _db.rawQuery('''
      SELECT pu.*, s.name AS supplier_name
        FROM purchases pu JOIN suppliers s ON s.id = pu.supplier_id
       WHERE pu.id = ?
    ''', [id]);
    if (rows.isEmpty) return null;
    final r = rows.first;
    final lines = await _db.rawQuery('''
      SELECT pl.*, p.name || CASE WHEN p.size IS NULL THEN '' ELSE ' (' || p.size || ')' END AS product_name,
             p.code AS product_code, p.unit AS product_unit
        FROM purchase_lines pl JOIN products p ON p.id = pl.product_id
       WHERE pl.purchase_id = ?
       ORDER BY pl.id
    ''', [id]);
    return Purchase(
      id: r['id'] as int,
      date: r['date'] as String,
      supplierId: r['supplier_id'] as int,
      billNo: r['bill_no'] as String?,
      notes: r['notes'] as String?,
      supplierName: r['supplier_name'] as String,
      lines: lines.map(PurchaseLine.fromRow).toList(),
    );
  }

  /// Purchase history, newest first.
  Future<List<PurchaseSummary>> list({
    DateRange range = DateRange.all,
    int? supplierId,
    int? productId,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (range.from != null) {
      where.add('pu.date >= ?');
      args.add(range.from);
    }
    if (range.to != null) {
      where.add('pu.date <= ?');
      args.add(range.to);
    }
    if (supplierId != null) {
      where.add('pu.supplier_id = ?');
      args.add(supplierId);
    }
    if (productId != null) {
      where.add('EXISTS(SELECT 1 FROM purchase_lines x WHERE x.purchase_id = pu.id AND x.product_id = ?)');
      args.add(productId);
    }
    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery('''
      SELECT pu.id, pu.date, pu.bill_no, s.name AS supplier_name,
             COUNT(pl.id) AS item_count,
             COALESCE(SUM(pl.total_paise), 0) AS total_paise,
             GROUP_CONCAT(p.name, ', ') AS items
        FROM purchases pu
        JOIN suppliers s ON s.id = pu.supplier_id
        LEFT JOIN purchase_lines pl ON pl.purchase_id = pu.id
        LEFT JOIN products p ON p.id = pl.product_id
        $whereSql
       GROUP BY pu.id
       ORDER BY pu.date DESC, pu.id DESC
    ''', args);
    return rows
        .map((r) => PurchaseSummary(
              id: r['id'] as int,
              date: r['date'] as String,
              supplierName: r['supplier_name'] as String,
              itemCount: r['item_count'] as int,
              totalPaise: r['total_paise'] as int,
              itemsPreview: (r['items'] as String?) ?? '',
              billNo: r['bill_no'] as String?,
            ))
        .toList();
  }

  /// The most recent purchase line of a product, to pre-fill rates.
  Future<PurchaseLine?> lastLineFor(int productId) async {
    final rows = await _db.rawQuery('''
      SELECT pl.* FROM purchase_lines pl JOIN purchases pu ON pu.id = pl.purchase_id
       WHERE pl.product_id = ?
       ORDER BY pu.date DESC, pu.id DESC LIMIT 1
    ''', [productId]);
    return rows.isEmpty ? null : PurchaseLine.fromRow(rows.first);
  }

  /// Total cost for a line from quantity, weight and rate.
  static int lineTotal({
    required PriceBasis basis,
    required int qtyMilli,
    int? weightMilli,
    required int ratePaise,
  }) =>
      basis == PriceBasis.kg
          ? Money.times(ratePaise, weightMilli ?? 0)
          : Money.times(ratePaise, qtyMilli);
}
