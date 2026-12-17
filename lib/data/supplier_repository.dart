import 'package:sqflite/sqflite.dart';

import 'app_exception.dart';
import 'models.dart';

/// Supplier with purchase totals, for the suppliers list.
class SupplierWithTotals {
  const SupplierWithTotals(
    this.supplier,
    this.purchaseCount,
    this.totalPaise,
    this.lastDate,
  );

  final Supplier supplier;
  final int purchaseCount;
  final int totalPaise;
  final String? lastDate;
}

class SupplierRepository {
  SupplierRepository(this._db);

  final Database _db;

  Future<List<Supplier>> list({
    String query = '',
    bool includeInactive = false,
  }) async {
    final rows = await _query(query, includeInactive);
    return rows.map(Supplier.fromRow).toList();
  }

  Future<List<SupplierWithTotals>> listWithTotals({
    String query = '',
    bool includeInactive = false,
  }) async {
    final rows = await _query(query, includeInactive, withTotals: true);
    return rows
        .map(
          (r) => SupplierWithTotals(
            Supplier.fromRow(r),
            r['purchase_count'] as int,
            r['total_paise'] as int,
            r['last_date'] as String?,
          ),
        )
        .toList();
  }

  Future<List<Map<String, Object?>>> _query(
    String query,
    bool includeInactive, {
    bool withTotals = false,
  }) {
    final where = <String>[];
    final args = <Object?>[];
    if (!includeInactive) where.add('s.active = 1');
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      where.add(
        "(s.name_norm LIKE ? ESCAPE '\\' OR COALESCE(s.phone, '') LIKE ? ESCAPE '\\')",
      );
      final like =
          '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
      args.addAll([like, like]);
    }
    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final totals = withTotals
        ? ''',
          (SELECT COUNT(*) FROM purchases pu WHERE pu.supplier_id = s.id) AS purchase_count,
          COALESCE((SELECT SUM(pl.total_paise) FROM purchase_lines pl
                      JOIN purchases pu ON pu.id = pl.purchase_id
                     WHERE pu.supplier_id = s.id), 0) AS total_paise,
          (SELECT MAX(pu.date) FROM purchases pu WHERE pu.supplier_id = s.id) AS last_date'''
        : '';
    return _db.rawQuery(
      'SELECT s.* $totals FROM suppliers s $whereSql ORDER BY s.name_norm',
      args,
    );
  }

  Future<Supplier?> get(int id) async {
    final rows = await _db.query('suppliers', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Supplier.fromRow(rows.first);
  }

  Future<void> _validate(Supplier s) async {
    if (s.name.trim().isEmpty) {
      throw AppException((t) => t.errEnterSupplierName);
    }
    final rows = await _db.query(
      'suppliers',
      where: s.id == null ? 'name_norm = ?' : 'name_norm = ? AND id <> ?',
      whereArgs: [Supplier.normalizeName(s.name), ?s.id],
    );
    if (rows.isNotEmpty) {
      final name = rows.first['name'] as String;
      throw AppException((t) => t.errSupplierExists(name));
    }
  }

  Future<int> insert(Supplier s) async {
    await _validate(s);
    final now = DateTime.now().toIso8601String();
    return _db.insert('suppliers', {
      ...s.toRow(),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> update(Supplier s) async {
    if (s.id == null) throw ArgumentError('Supplier id is required for update');
    await _validate(s);
    await _db.update(
      'suppliers',
      {...s.toRow(), 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<bool> hasPurchases(int id) async {
    final rows = await _db.rawQuery(
      'SELECT EXISTS(SELECT 1 FROM purchases WHERE supplier_id = ?) AS used',
      [id],
    );
    return (rows.first['used'] as int) == 1;
  }

  Future<void> delete(int id) async {
    if (await hasPurchases(id)) {
      throw AppException((t) => t.errSupplierHasPurchases);
    }
    await _db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setActive(int id, bool active) => _db.update(
    'suppliers',
    {'active': active ? 1 : 0, 'updated_at': DateTime.now().toIso8601String()},
    where: 'id = ?',
    whereArgs: [id],
  );
}
