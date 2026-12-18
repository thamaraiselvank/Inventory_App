import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

void main() {
  test('creates all tables', () async {
    final db = await openTestDatabase();
    final rows = await db.db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    );
    final names = rows.map((r) => r['name']).toSet();
    expect(
      names,
      containsAll([
        'settings',
        'shop',
        'products',
        'suppliers',
        'purchases',
        'purchase_lines',
        'sales',
        'sale_lines',
        'adjustments',
      ]),
    );
    await db.close();
  });

  test('settings store and overwrite values', () async {
    final db = await openTestDatabase();
    final settings = SettingsRepository(db.db);
    expect(await settings.get('theme_mode'), isNull);
    await settings.set('theme_mode', 'dark');
    await settings.set('theme_mode', 'light');
    expect(await settings.get('theme_mode'), 'light');
    await db.close();
  });

  test('upgrading a version 1 database keeps its data and adds the new columns', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('stockora_db');
    final path = '${dir.path}/old.db';
    final factory = databaseFactoryFfiNoIsolate;
    // The two tables that changed, as version 1 created them.
    final old = await factory.openDatabase(path, options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) async {
        await db.execute('CREATE TABLE shop (id INTEGER PRIMARY KEY CHECK (id = 1), name TEXT NOT NULL, '
            'owner_name TEXT, phone TEXT, address TEXT, gst_no TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL, '
            'code_norm TEXT NOT NULL UNIQUE, name TEXT NOT NULL, name_norm TEXT NOT NULL, size TEXT, category TEXT, '
            'unit TEXT NOT NULL, opening_milli INTEGER NOT NULL DEFAULT 0, selling_price_paise INTEGER, '
            'low_stock_milli INTEGER, active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)');
        await db.insert('shop', {'id': 1, 'name': 'Lakshmi Vessels', 'created_at': 'x', 'updated_at': 'x'});
        await db.insert('products', {'code': 'TB-01', 'code_norm': 'TB-01', 'name': 'Tiffin Box',
            'name_norm': 'tiffin box', 'unit': 'piece', 'created_at': 'x', 'updated_at': 'x'});
      },
    ));
    await old.close();

    final db = await AppDatabase.open(factory: factory, path: path);
    expect(await db.db.getVersion(), AppDatabase.schemaVersion);
    final shop = (await db.db.query('shop')).single;
    expect(shop['name'], 'Lakshmi Vessels');
    expect(shop.containsKey('name_ta'), isTrue);
    final product = (await db.db.query('products')).single;
    expect(product['code'], 'TB-01');
    expect(product.containsKey('item_no'), isTrue);
    expect(product.containsKey('cost_price_paise'), isTrue);
    await db.close();
    await dir.delete(recursive: true);
  });
}
