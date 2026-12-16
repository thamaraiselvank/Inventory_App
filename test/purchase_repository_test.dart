import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/data/app_exception.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/purchase_repository.dart';
import 'package:inventory_app/data/supplier_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late ProductRepository products;
  late SupplierRepository suppliers;
  late PurchaseRepository purchases;
  late int tiffinId;
  late int scrapId;
  late int supplierId;

  setUp(() async {
    db = await openTestDatabase();
    products = ProductRepository(db.db);
    suppliers = SupplierRepository(db.db);
    purchases = PurchaseRepository(db.db);
    tiffinId = await products.insert(const Product(code: 'TB-01', name: 'Tiffin Box'));
    scrapId = await products.insert(const Product(code: 'SC-01', name: 'Steel', unit: StockUnit.kg));
    supplierId = await suppliers.insert(const Supplier(name: 'Sri Murugan Steels'));
  });

  tearDown(() => db.close());

  Future<int> stock(int id) async => (await products.get(id))!.stockMilli;

  PurchaseLine tiffinLine(int qty, {int rate = 18000}) => PurchaseLine(
        productId: tiffinId,
        qtyMilli: qty * 1000,
        ratePaise: rate,
        totalPaise: rate * qty,
      );

  group('suppliers', () {
    test('names are unique ignoring case and extra spaces', () async {
      await expectLater(
        suppliers.insert(const Supplier(name: ' sri  murugan steels ')),
        throwsA(isA<AppException>()),
      );
    });

    test('supplier with purchases cannot be deleted', () async {
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(5)]));
      await expectLater(suppliers.delete(supplierId), throwsA(isA<AppException>()));
      final unused = await suppliers.insert(const Supplier(name: 'Other'));
      await suppliers.delete(unused);
      expect(await suppliers.get(unused), isNull);
    });

    test('lists purchase totals', () async {
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(20)]));
      final t = (await suppliers.listWithTotals()).single;
      expect(t.purchaseCount, 1);
      expect(t.totalPaise, 360000);
      expect(t.lastDate, '2026-12-10');
    });
  });

  group('purchases', () {
    test('buying 20 tiffin boxes raises stock by 20', () async {
      expect(await stock(tiffinId), 0);
      await purchases.create(Purchase(
        date: '2026-12-10',
        supplierId: supplierId,
        billNo: 'A-12',
        lines: [tiffinLine(20)],
      ));
      expect(await stock(tiffinId), 20000);
    });

    test('a purchase can hold several products', () async {
      final id = await purchases.create(Purchase(
        date: '2026-12-10',
        supplierId: supplierId,
        lines: [
          tiffinLine(10),
          PurchaseLine(productId: scrapId, qtyMilli: 2500, ratePaise: 45000, totalPaise: 112500),
        ],
      ));
      expect(await stock(tiffinId), 10000);
      expect(await stock(scrapId), 2500);
      final p = (await purchases.get(id))!;
      expect(p.lines, hasLength(2));
      expect(p.totalPaise, 180000 + 112500);
      expect(p.supplierName, 'Sri Murugan Steels');
    });

    test('per-kg pricing needs a weight and computes cost per piece', () async {
      await expectLater(
        purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [
          PurchaseLine(productId: tiffinId, qtyMilli: 10000, priceBasis: PriceBasis.kg, ratePaise: 40000, totalPaise: 0),
        ])),
        throwsA(isA<AppException>()),
      );
      final total = PurchaseRepository.lineTotal(
        basis: PriceBasis.kg,
        qtyMilli: 10000,
        weightMilli: 4500,
        ratePaise: 40000,
      );
      expect(total, 180000); // 4.5 kg x 400
      final line = PurchaseLine(
        productId: tiffinId,
        qtyMilli: 10000,
        priceBasis: PriceBasis.kg,
        weightMilli: 4500,
        ratePaise: 40000,
        totalPaise: total,
      );
      expect(line.costPerUnitPaise, 18000);
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [line]));
      expect(await stock(tiffinId), 10000);
    });

    test('rejects empty purchases, missing supplier and fractional pieces', () async {
      await expectLater(
        purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId)),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        purchases.create(Purchase(date: '2026-12-10', supplierId: 999, lines: [tiffinLine(1)])),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [
          PurchaseLine(productId: tiffinId, qtyMilli: 1500, ratePaise: 100, totalPaise: 150),
        ])),
        throwsA(isA<AppException>()),
      );
      expect(await stock(tiffinId), 0, reason: 'failed saves change nothing');
    });

    test('editing a purchase recalculates stock', () async {
      final id = await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(20)]));
      await purchases.update(Purchase(id: id, date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(15)]));
      expect(await stock(tiffinId), 15000);
    });

    test('deleting a purchase removes its stock', () async {
      final id = await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(20)]));
      await purchases.delete(id);
      expect(await stock(tiffinId), 0);
      expect(await purchases.get(id), isNull);
    });

    test('history filters by date range and supplier, newest first', () async {
      final other = await suppliers.insert(const Supplier(name: 'Kumar Traders'));
      await purchases.create(Purchase(date: '2026-11-02', supplierId: supplierId, lines: [tiffinLine(1)]));
      await purchases.create(Purchase(date: '2026-12-05', supplierId: other, lines: [tiffinLine(2)]));
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(3)]));

      final all = await purchases.list();
      expect(all.map((p) => p.date), ['2026-12-10', '2026-12-05', '2026-11-02']);
      expect(all.first.itemsPreview, 'Tiffin Box');

      final dec = await purchases.list(range: const DateRange('2026-12-01', '2026-12-31', 'Dec'));
      expect(dec, hasLength(2));

      final bySupplier = await purchases.list(supplierId: other);
      expect(bySupplier.single.supplierName, 'Kumar Traders');

      final byProduct = await purchases.list(productId: scrapId);
      expect(byProduct, isEmpty);
    });

    test('last purchase line is used to pre-fill the rate', () async {
      await purchases.create(Purchase(date: '2026-11-02', supplierId: supplierId, lines: [tiffinLine(1, rate: 17000)]));
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(1, rate: 19000)]));
      expect((await purchases.lastLineFor(tiffinId))!.ratePaise, 19000);
    });

    test('product with purchases cannot be deleted', () async {
      await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [tiffinLine(1)]));
      await expectLater(products.delete(tiffinId), throwsA(isA<AppException>()));
    });
  });
}
