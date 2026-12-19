import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/app_exception.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/shop_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late ProductRepository products;

  setUp(() async {
    db = await openTestDatabase();
    products = ProductRepository(db.db);
  });

  tearDown(() => db.close());

  Product tiffin({String code = 'TB-01'}) => Product(
        code: code,
        name: 'Tiffin Box',
        size: '3 tier',
        category: 'Tiffin',
        openingMilli: 10000,
      );

  group('shop', () {
    test('saves and updates shop details', () async {
      final shops = ShopRepository(db.db);
      expect(await shops.get(), isNull);
      await shops.save(const Shop(name: 'Sri Lakshmi Vessels', phone: ' '));
      var shop = await shops.get();
      expect(shop!.name, 'Sri Lakshmi Vessels');
      expect(shop.phone, isNull, reason: 'blank optional fields are stored as null');
      await shops.save(const Shop(name: 'Lakshmi Steels'));
      shop = await shops.get();
      expect(shop!.name, 'Lakshmi Steels');
      expect(shop.nameTa, isNull);
    });

    test('keeps a Tamil name and a name typed over two lines', () async {
      final shops = ShopRepository(db.db);
      await shops.save(const Shop(name: 'Sri Lakshmi\nVessels Stores ', nameTa: ' ஸ்ரீ லட்சுமி பாத்திரக் கடை '));
      final shop = await shops.get();
      expect(shop!.name, 'Sri Lakshmi\nVessels Stores');
      expect(shop.oneLineName, 'Sri Lakshmi Vessels Stores');
      expect(shop.nameTa, 'ஸ்ரீ லட்சுமி பாத்திரக் கடை');
    });

    test('requires a shop name', () async {
      expect(
        () => ShopRepository(db.db).save(const Shop(name: '  ')),
        throwsA(isA<AppException>()),
      );
    });
  });

  test('keeps the purchase price typed on the product', () async {
    final id = await products.insert(const Product(code: 'TB-01', name: 'Tiffin Box', costPricePaise: 18000));
    expect((await products.get(id))!.costPricePaise, 18000);
    final p = (await products.get(id))!;
    await products.update(Product(id: id, code: p.code, name: p.name));
    expect((await products.get(id))!.costPricePaise, isNull, reason: 'it can be cleared');
    await expectLater(
      products.insert(const Product(code: 'X-1', name: 'Bad', costPricePaise: -1)),
      throwsA(anything),
      reason: 'never negative',
    );
  });

  group('product code uniqueness', () {
    test('rejects the same code ignoring case and spaces', () async {
      await products.insert(tiffin(code: 'TB-01'));
      await expectLater(
        products.insert(tiffin(code: ' tb-01 ')),
        throwsA(isA<AppException>().having(
          (e) => e.message,
          'message',
          contains('already used by Tiffin Box (3 tier)'),
        )),
      );
    });

    test('allows keeping its own code on update', () async {
      final id = await products.insert(tiffin());
      final p = (await products.get(id))!;
      await products.update(Product(
        id: id,
        code: 'tb-01',
        name: 'Tiffin Box Steel',
        unit: p.unit,
        openingMilli: p.openingMilli,
      ));
      expect((await products.get(id))!.name, 'Tiffin Box Steel');
    });

    test('rejects changing to another product\'s code', () async {
      await products.insert(tiffin(code: 'TB-01'));
      final id2 = await products.insert(tiffin(code: 'TB-02'));
      await expectLater(
        products.update(Product(id: id2, code: 'TB-01', name: 'Tiffin Box')),
        throwsA(isA<AppException>()),
      );
    });

    test('findByCode finds the owner', () async {
      await products.insert(tiffin(code: 'TB-01'));
      expect((await products.findByCode('tb-01'))?.name, 'Tiffin Box');
      expect(await products.findByCode('TB-99'), isNull);
    });
  });

  group('validation', () {
    test('requires code and name', () async {
      await expectLater(
        products.insert(const Product(code: ' ', name: 'Plate')),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        products.insert(const Product(code: 'P1', name: '')),
        throwsA(isA<AppException>()),
      );
    });

    test('piece products need whole opening stock', () async {
      await expectLater(
        products.insert(const Product(code: 'P1', name: 'Plate', openingMilli: 2500)),
        throwsA(isA<AppException>()),
      );
      await products.insert(
        const Product(code: 'K1', name: 'Steel scrap', unit: StockUnit.kg, openingMilli: 2500),
      );
    });
  });

  group('listing and search', () {
    setUp(() async {
      await products.insert(tiffin(code: 'TB-01'));
      await products.insert(const Product(code: 'PL-10', name: 'Dinner Plate', size: '10 inch'));
      await products.insert(const Product(code: 'TM-01', name: 'டம்ளர்', openingMilli: 5000, itemNo: '12'));
    });

    test('keeps the product number, and finds a product by its exact number', () async {
      expect((await products.list(query: 'TM-01')).single.itemNo, '12');
      expect((await products.list(query: '12')).single.code, 'TM-01');
      expect(await products.list(query: '2'), isEmpty, reason: 'a number matches only in full');
      expect((await products.list(query: 'TB-01')).single.itemNo, isNull);
    });

    test('sets, trims and clears only the product number', () async {
      final before = (await products.list(query: 'TM-01')).single;
      await products.setItemNo(before.id!, ' 45 ');
      final after = (await products.get(before.id!))!;
      expect(after.toRow(), {...before.toRow(), 'item_no': '45'});
      expect(after.stockMilli, 5000);
      await products.setItemNo(before.id!, '  ');
      expect((await products.get(before.id!))!.itemNo, isNull);
    });

    test('new product stock equals opening stock', () async {
      final list = await products.list(query: 'TB-01');
      expect(list.single.stockMilli, 10000);
    });

    test('searches by code, name, size and Tamil text', () async {
      expect((await products.list(query: 'pl-')).single.code, 'PL-10');
      expect((await products.list(query: 'tiffin')).single.code, 'TB-01');
      expect((await products.list(query: '10 inch')).single.code, 'PL-10');
      expect((await products.list(query: 'டம்')).single.code, 'TM-01');
      expect(await products.list(query: 'cooker'), isEmpty);
    });

    test('treats % and _ literally', () async {
      expect(await products.list(query: '%'), isEmpty);
      expect(await products.list(query: '_'), isEmpty);
    });

    test('filters out-of-stock and low-stock products', () async {
      // Dinner plate has 0 stock.
      expect((await products.list(filter: StockFilter.out)).single.code, 'PL-10');
      final c = await products.counts();
      expect(c.total, 3);
      expect(c.out, 1);
    });

    test('inactive products are hidden unless requested', () async {
      final plate = (await products.list(query: 'PL-10')).single;
      await products.setActive(plate.id!, false);
      expect(await products.list(query: 'PL-10'), isEmpty);
      expect(await products.list(query: 'PL-10', includeInactive: true), hasLength(1));
    });

    test('lists categories', () async {
      expect(await products.categories(), ['Tiffin']);
    });
  });

  test('a product without history can be deleted', () async {
    final id = await products.insert(tiffin());
    await products.delete(id);
    expect(await products.get(id), isNull);
  });
}
