import 'package:sqflite/sqflite.dart';

import 'app_exception.dart';
import 'models.dart';

class ShopRepository {
  ShopRepository(this._db);

  final Database _db;

  Future<Shop?> get() async {
    final rows = await _db.query('shop', where: 'id = 1');
    return rows.isEmpty ? null : Shop.fromRow(rows.first);
  }

  Future<void> save(Shop shop) async {
    if (shop.name.trim().isEmpty) {
      throw AppException((t) => t.errEnterShopName);
    }
    final now = DateTime.now().toIso8601String();
    final existing = await get();
    if (existing == null) {
      await _db.insert('shop', {
        'id': 1,
        ...shop.toRow(),
        'created_at': now,
        'updated_at': now,
      });
    } else {
      await _db.update('shop', {
        ...shop.toRow(),
        'updated_at': now,
      }, where: 'id = 1');
    }
  }
}
