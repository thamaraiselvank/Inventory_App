import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/app_exception.dart';
import 'package:inventory_app/data/backup.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/purchase_repository.dart';
import 'package:inventory_app/data/sale_repository.dart';
import 'package:inventory_app/data/adjustment_repository.dart';
import 'package:inventory_app/data/settings_repository.dart';
import 'package:inventory_app/data/shop_repository.dart';
import 'package:inventory_app/data/supplier_repository.dart';
import 'package:inventory_app/l10n/l10n.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

/// Every row of every data table, for comparing two databases.
Future<Map<String, List<Map<String, Object?>>>> dump(AppDatabase db) async => {
      for (final t in BackupService.tables) t: await db.db.query(t, orderBy: t == 'shop' ? null : 'id'),
    };

/// A shop with Tamil and English names, a purchase, a sale and an adjustment.
Future<void> fill(AppDatabase db) async {
  await ShopRepository(db.db).save(const Shop(name: 'ஸ்ரீ லட்சுமி பாத்திரக் கடை', phone: '98400 12345'));
  final products = ProductRepository(db.db);
  final tiffin = await products.insert(const Product(code: 'TB-01', name: 'டிபன் பாக்ஸ்', size: '3 அடுக்கு', sellingPricePaise: 25000));
  final plate = await products.insert(const Product(code: 'PL-10', name: 'Plate', unit: StockUnit.dozen, openingMilli: 5000));
  final kumar = await SupplierRepository(db.db).insert(const Supplier(name: 'Kumar Traders'));
  await PurchaseRepository(db.db).create(Purchase(date: '2026-12-10', supplierId: kumar, billNo: 'K-77', lines: [
    PurchaseLine(productId: tiffin, qtyMilli: 20000, ratePaise: 18000, totalPaise: 360000),
    PurchaseLine(productId: plate, qtyMilli: 2000, priceBasis: PriceBasis.kg, weightMilli: 4500, ratePaise: 30000, totalPaise: 135000),
  ]));
  await SaleRepository(db.db).create(Sale(date: '2026-12-12', customerName: 'ரமேஷ்', lines: [
    SaleLine(productId: tiffin, qtyMilli: 2000, ratePaise: 25000, totalPaise: 48000),
  ]));
  await AdjustmentRepository(db.db).create(Adjustment(date: '2026-12-13', productId: plate, qtyMilli: -1000, reason: 'Damaged'));
}

void main() {
  late AppDatabase source;
  late AppDatabase target;
  late Directory dir;

  setUp(() async {
    source = await openTestDatabase();
    // A second in-memory database would be the same connection (sqflite
    // shares one per path), so the target is a real file.
    dir = Directory.systemTemp.createTempSync('backup_test');
    target = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: p.join(dir.path, 'target.db'));
  });

  tearDown(() async {
    await source.close();
    await target.close();
    dir.deleteSync(recursive: true);
  });

  /// Expects [action] to throw an [AppException] whose English text is [message].
  Future<void> expectError(Future<Object?> Function() action, String message) async {
    try {
      await action();
      fail('expected: $message');
    } on AppException catch (e) {
      expect(e.message, message);
    }
  }

  test('source and target are separate databases', () async {
    await fill(source);
    expect(await ProductRepository(target.db).list(), isEmpty);
  });

  test('backup and restore copies every row exactly, Tamil text included', () async {
    await fill(source);
    final text = await BackupService(source.db).export();

    final backup = await BackupService(target.db).parse(text);
    expect(backup.info.shopName, 'ஸ்ரீ லட்சுமி பாத்திரக் கடை');
    expect(backup.info.products, 2);
    expect(backup.info.purchases, 1);
    expect(backup.info.sales, 1);
    await BackupService(target.db).restore(backup);

    expect(await dump(target), await dump(source));
    final restored = ProductRepository(target.db);
    expect((await restored.findByCode('TB-01'))!.stockMilli, 18000);
    expect((await restored.findByCode('PL-10'))!.stockMilli, 6000);
  });

  test('new records after a restore continue the id sequence', () async {
    await fill(source);
    final service = BackupService(target.db);
    await service.restore(await service.parse(await BackupService(source.db).export()));
    final id = await ProductRepository(target.db).insert(const Product(code: 'CK-01', name: 'Cooker'));
    expect(id, 3);
  });

  test('restore replaces existing data instead of merging', () async {
    await fill(source);
    await ShopRepository(target.db).save(const Shop(name: 'Old shop'));
    await ProductRepository(target.db).insert(const Product(code: 'OLD-1', name: 'Old product'));

    final service = BackupService(target.db);
    await service.restore(await service.parse(await BackupService(source.db).export()));

    expect(await dump(target), await dump(source));
    expect(await ProductRepository(target.db).findByCode('OLD-1'), isNull);
  });

  test('device settings are not in the backup and survive a restore', () async {
    await fill(source);
    await SettingsRepository(source.db).set('language', 'ta');
    final text = await BackupService(source.db).export();
    expect((jsonDecode(text)['tables'] as Map).containsKey('settings'), isFalse);

    await SettingsRepository(target.db).set('language', 'en');
    final service = BackupService(target.db);
    await service.restore(await service.parse(text));
    expect(await SettingsRepository(target.db).get('language'), 'en');
  });

  test('files that are not backups are refused', () async {
    final service = BackupService(target.db);
    final notBackup = english.errNotABackup;
    await expectError(() => service.parse('hello'), notBackup);
    await expectError(() => service.parse('[1, 2]'), notBackup);
    await expectError(() => service.parse('{"app": "other", "tables": {}}'), notBackup);
    await expectError(() => service.parse('{"app": "shop-stock", "format": 1, "schemaVersion": 1, "tables": {"products": 5}}'), notBackup);
  });

  test('a backup from a newer app version is refused', () async {
    await fill(source);
    final json = jsonDecode(await BackupService(source.db).export()) as Map<String, dynamic>;
    json['schemaVersion'] = AppDatabase.schemaVersion + 1;
    await expectError(() => BackupService(target.db).parse(jsonEncode(json)), english.errBackupTooNew);
  });

  test('unknown columns in the file are ignored', () async {
    await fill(source);
    final json = jsonDecode(await BackupService(source.db).export()) as Map<String, dynamic>;
    ((json['tables'] as Map)['products'] as List).first['evil"; DROP TABLE products; --'] = 1;
    final service = BackupService(target.db);
    await service.restore(await service.parse(jsonEncode(json)));
    expect(await dump(target), await dump(source));
  });

  group('a bad backup changes nothing on the phone', () {
    Future<Map<String, dynamic>> edited(void Function(Map tables) change) async {
      await fill(source);
      final json = jsonDecode(await BackupService(source.db).export()) as Map<String, dynamic>;
      change(json['tables'] as Map);
      return json;
    }

    setUp(() async {
      await ShopRepository(target.db).save(const Shop(name: 'Current shop'));
      await ProductRepository(target.db).insert(const Product(code: 'CUR-1', name: 'Current product', openingMilli: 3000));
    });

    test('a line pointing at a missing product', () async {
      final json = await edited((t) => (t['sale_lines'] as List).first['product_id'] = 99);
      final before = await dump(target);
      final service = BackupService(target.db);
      await expectError(() async => service.restore(await service.parse(jsonEncode(json))), english.errBackupDamaged);
      expect(await dump(target), before);
    });

    test('a sale of more than was in stock', () async {
      final json = await edited((t) => (t['sale_lines'] as List).first['qty_milli'] = 500000);
      final before = await dump(target);
      final service = BackupService(target.db);
      try {
        await service.restore(await service.parse(jsonEncode(json)));
        fail('restore should be refused');
      } on AppException catch (e) {
        expect(e.message, startsWith('Not enough stock of டிபன் பாக்ஸ் (3 அடுக்கு)'));
      }
      expect(await dump(target), before);
    });
  });
}
