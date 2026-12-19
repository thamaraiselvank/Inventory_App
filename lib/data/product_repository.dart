import 'package:sqflite/sqflite.dart';

import '../l10n/l10n.dart';
import 'app_exception.dart';
import 'models.dart';
import 'stock_ledger.dart';

enum StockFilter { all, low, out }

class ProductRepository {
  ProductRepository(this._db);

  final Database _db;

  static String _like(String q) =>
      '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';

  /// Products with their current stock. [query] matches code, name or size,
  /// or is exactly the product's number.
  /// Exact code matches come first, then alphabetical by name.
  Future<List<Product>> list({
    String query = '',
    bool includeInactive = false,
    StockFilter filter = StockFilter.all,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (!includeInactive) where.add('p.active = 1');
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add(
        r"(p.code_norm LIKE ? ESCAPE '\' OR p.name_norm LIKE ? ESCAPE '\' "
        r"OR LOWER(COALESCE(p.size, '')) LIKE ? ESCAPE '\' "
        r"OR LOWER(COALESCE(p.item_no, '')) = ?)",
      );
      args.addAll([
        _like(Product.normalizeCode(q)),
        _like(q.toLowerCase()),
        _like(q.toLowerCase()),
        q.toLowerCase(),
      ]);
    }
    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery(
      '''
      SELECT * FROM (
        SELECT p.*, ${StockLedger.stockSql} AS stock_milli FROM products p $whereSql
      )
      ORDER BY CASE WHEN code_norm = ? THEN 0 ELSE 1 END, name_norm, size
    ''',
      [...args, Product.normalizeCode(q)],
    );
    final products = rows.map(Product.fromRow).toList();
    switch (filter) {
      case StockFilter.all:
        return products;
      case StockFilter.low:
        return products.where((p) => p.isLow || p.isOut).toList();
      case StockFilter.out:
        return products.where((p) => p.isOut).toList();
    }
  }

  Future<Product?> get(int id) async {
    final rows = await _db.rawQuery(
      'SELECT p.*, ${StockLedger.stockSql} AS stock_milli FROM products p WHERE p.id = ?',
      [id],
    );
    return rows.isEmpty ? null : Product.fromRow(rows.first);
  }

  /// The product already using [code] (case/space-insensitive), if any.
  Future<Product?> findByCode(String code, {int? excludeId}) async {
    final rows = await _db.rawQuery(
      'SELECT p.*, ${StockLedger.stockSql} AS stock_milli FROM products p '
      'WHERE p.code_norm = ?${excludeId == null ? '' : ' AND p.id <> ?'}',
      [Product.normalizeCode(code), ?excludeId],
    );
    return rows.isEmpty ? null : Product.fromRow(rows.first);
  }

  Future<List<String>> categories() async {
    final rows = await _db.rawQuery(
      'SELECT DISTINCT category FROM products WHERE category IS NOT NULL ORDER BY category',
    );
    return rows.map((r) => r['category'] as String).toList();
  }

  Future<void> _validate(Product p) async {
    if (p.code.trim().isEmpty) throw AppException((t) => t.errEnterCode);
    if (p.name.trim().isEmpty) throw AppException((t) => t.errEnterProductName);
    if (p.openingMilli < 0) throw AppException((t) => t.errOpeningNegative);
    if (!p.unit.allowsDecimal && p.openingMilli % 1000 != 0) {
      throw AppException((t) => t.errOpeningWhole(t.unitShort(p.unit)));
    }
    final owner = await findByCode(p.code, excludeId: p.id);
    if (owner != null) {
      throw AppException((t) => t.errCodeUsed(owner.code, owner.displayName));
    }
  }

  Future<int> insert(Product p) async {
    await _validate(p);
    final now = DateTime.now().toIso8601String();
    return _db.insert('products', {
      ...p.toRow(),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> update(Product p) async {
    if (p.id == null) throw ArgumentError('Product id is required for update');
    await _validate(p);
    final old = await get(p.id!);
    if (old == null) throw AppException((t) => t.errProductNotFound);
    if (old.unit != p.unit && await hasTransactions(p.id!)) {
      throw AppException((t) => t.errUnitLocked);
    }
    await _db.transaction((tx) async {
      await tx.update(
        'products',
        {...p.toRow(), 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [p.id],
      );
      await StockLedger.ensureNeverNegative(tx, [p.id!]);
    });
  }

  Future<bool> hasTransactions(int id) async {
    final rows = await _db.rawQuery(
      '''
      SELECT EXISTS(SELECT 1 FROM purchase_lines WHERE product_id = ?)
          OR EXISTS(SELECT 1 FROM sale_lines WHERE product_id = ?)
          OR EXISTS(SELECT 1 FROM adjustments WHERE product_id = ?) AS used
    ''',
      [id, id, id],
    );
    return (rows.first['used'] as int) == 1;
  }

  /// Deletes a product that has never been bought, sold or adjusted.
  /// Products with history must be marked inactive instead.
  Future<void> delete(int id) async {
    if (await hasTransactions(id)) {
      throw AppException((t) => t.errProductHasHistory);
    }
    await _db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setActive(int id, bool active) => _db.update(
    'products',
    {'active': active ? 1 : 0, 'updated_at': DateTime.now().toIso8601String()},
    where: 'id = ?',
    whereArgs: [id],
  );

  /// Sets only the product's number (blank clears it), leaving the rest as is.
  Future<void> setItemNo(int id, String? itemNo) {
    final value = itemNo?.trim() ?? '';
    return _db.update(
      'products',
      {
        'item_no': value.isEmpty ? null : value,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<({int total, int low, int out})> counts() async {
    final all = await list();
    return (
      total: all.length,
      low: all.where((p) => p.isLow).length,
      out: all.where((p) => p.isOut).length,
    );
  }
}
