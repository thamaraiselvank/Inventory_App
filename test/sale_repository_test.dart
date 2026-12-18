import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/data/adjustment_repository.dart';
import 'package:inventory_app/data/app_exception.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/purchase_repository.dart';
import 'package:inventory_app/data/sale_repository.dart';
import 'package:inventory_app/data/supplier_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late ProductRepository products;
  late PurchaseRepository purchases;
  late SaleRepository sales;
  late AdjustmentRepository adjustments;
  late int tiffinId;
  late int plateId;
  late int supplierId;

  setUp(() async {
    db = await openTestDatabase();
    products = ProductRepository(db.db);
    purchases = PurchaseRepository(db.db);
    sales = SaleRepository(db.db);
    adjustments = AdjustmentRepository(db.db);
    tiffinId = await products.insert(const Product(code: 'TB-01', name: 'Tiffin Box', sellingPricePaise: 25000));
    plateId = await products.insert(const Product(code: 'PL-10', name: 'Plate', openingMilli: 5000, itemNo: '7'));
    supplierId = await SupplierRepository(db.db).insert(const Supplier(name: 'Sri Murugan Steels'));
    // 20 tiffin boxes bought on 10 Dec.
    await purchases.create(Purchase(date: '2026-12-10', supplierId: supplierId, lines: [
      PurchaseLine(productId: tiffinId, qtyMilli: 20000, ratePaise: 18000, totalPaise: 360000),
    ]));
  });

  tearDown(() => db.close());

  Future<int> stock(int id) async => (await products.get(id))!.stockMilli;

  SaleLine line(int productId, int qty, {int rate = 25000}) =>
      SaleLine(productId: productId, qtyMilli: qty * 1000, ratePaise: rate, totalPaise: rate * qty);

  group('sales', () {
    test('selling 2 tiffin boxes reduces stock from 20 to 18', () async {
      expect(await stock(tiffinId), 20000);
      await sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 2)]));
      expect(await stock(tiffinId), 18000);
    });

    test('a sale can hold several products', () async {
      final id = await sales.create(Sale(
        date: '2026-12-12',
        customerName: 'Ravi',
        lines: [line(tiffinId, 1), line(plateId, 2, rate: 6000)],
      ));
      expect(await stock(tiffinId), 19000);
      expect(await stock(plateId), 3000);
      final s = (await sales.get(id))!;
      expect(s.totalPaise, 25000 + 12000);
      expect(s.customerName, 'Ravi');
      expect(s.lines.map((l) => l.productCode), ['TB-01', 'PL-10']);
      expect(s.lines.map((l) => l.productItemNo), [null, '7'], reason: 'the bill prints the product number');
    });

    test('overselling is refused and nothing is saved', () async {
      await expectLater(
        sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 21)])),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('Not enough stock'))),
      );
      expect(await stock(tiffinId), 20000);
      expect(await sales.list(), isEmpty);
    });

    test('a back-dated sale before the stock arrived is refused', () async {
      // Tiffin boxes were bought on 10 Dec; nothing was in stock on 5 Dec.
      await expectLater(
        sales.create(Sale(date: '2026-12-05', lines: [line(tiffinId, 1)])),
        throwsA(isA<AppException>()),
      );
    });

    test('a purchase and a sale on the same day never conflict', () async {
      await sales.create(Sale(date: '2026-12-10', lines: [line(tiffinId, 20)]));
      expect(await stock(tiffinId), 0);
    });

    test('rejects duplicate products and fractional pieces', () async {
      await expectLater(
        sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 1), line(tiffinId, 1)])),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        sales.create(Sale(date: '2026-12-12', lines: [
          SaleLine(productId: tiffinId, qtyMilli: 500, ratePaise: 100, totalPaise: 50),
        ])),
        throwsA(isA<AppException>()),
      );
      await expectLater(sales.create(const Sale(date: '2026-12-12')), throwsA(isA<AppException>()));
    });

    test('editing a sale recalculates stock and still blocks overselling', () async {
      final id = await sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 5)]));
      await sales.update(Sale(id: id, date: '2026-12-12', lines: [line(tiffinId, 8)]));
      expect(await stock(tiffinId), 12000);
      await expectLater(
        sales.update(Sale(id: id, date: '2026-12-12', lines: [line(tiffinId, 25)])),
        throwsA(isA<AppException>()),
      );
      expect(await stock(tiffinId), 12000, reason: 'failed edit is rolled back');
    });

    test('deleting a sale returns its stock', () async {
      final id = await sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 5)]));
      await sales.delete(id);
      expect(await stock(tiffinId), 20000);
      expect(await sales.get(id), isNull);
    });

    test('a purchase whose stock was sold cannot be deleted or reduced', () async {
      final pid = (await purchases.list()).single.id;
      await sales.create(Sale(date: '2026-12-12', lines: [line(tiffinId, 15)]));
      await expectLater(purchases.delete(pid), throwsA(isA<AppException>()));
      await expectLater(
        purchases.update(Purchase(id: pid, date: '2026-12-10', supplierId: supplierId, lines: [
          PurchaseLine(productId: tiffinId, qtyMilli: 10000, ratePaise: 18000, totalPaise: 180000),
        ])),
        throwsA(isA<AppException>()),
      );
      // Moving the purchase after the sale date also fails.
      await expectLater(
        purchases.update(Purchase(id: pid, date: '2026-12-15', supplierId: supplierId, lines: [
          PurchaseLine(productId: tiffinId, qtyMilli: 20000, ratePaise: 18000, totalPaise: 360000),
        ])),
        throwsA(isA<AppException>()),
      );
      expect(await stock(tiffinId), 5000);
    });

    test('editing opening stock below what was sold is refused', () async {
      await sales.create(Sale(date: '2026-12-12', lines: [line(plateId, 5, rate: 6000)]));
      await expectLater(
        products.update(const Product(code: 'PL-10', name: 'Plate', openingMilli: 3000).copyWithId(plateId)),
        throwsA(isA<AppException>()),
      );
    });

    test('history filters by date and product, newest first', () async {
      await sales.create(Sale(date: '2026-12-11', lines: [line(tiffinId, 1)]));
      await sales.create(Sale(date: '2026-12-12', lines: [line(plateId, 1, rate: 6000)]));
      final all = await sales.list();
      expect(all.map((s) => s.date), ['2026-12-12', '2026-12-11']);
      expect((await sales.list(range: const DateRange('2026-12-12', '2026-12-12'))).single.itemsPreview, 'Plate');
      expect((await sales.list(productId: tiffinId)).single.date, '2026-12-11');
    });
  });

  group('adjustments', () {
    test('remove damaged stock and add returned stock', () async {
      await adjustments.create(Adjustment(date: '2026-12-12', productId: tiffinId, qtyMilli: -2000, reason: 'Damaged'));
      expect(await stock(tiffinId), 18000);
      await adjustments.create(Adjustment(date: '2026-12-13', productId: tiffinId, qtyMilli: 1000, reason: 'Customer return'));
      expect(await stock(tiffinId), 19000);
      final list = await adjustments.list(productId: tiffinId);
      expect(list.map((a) => a.reason), ['Customer return', 'Damaged']);
    });

    test('cannot remove more than in stock', () async {
      await expectLater(
        adjustments.create(Adjustment(date: '2026-12-12', productId: plateId, qtyMilli: -6000, reason: 'Lost / missing')),
        throwsA(isA<AppException>()),
      );
      expect(await stock(plateId), 5000);
    });

    test('requires a reason and non-zero quantity', () async {
      await expectLater(
        adjustments.create(Adjustment(date: '2026-12-12', productId: plateId, qtyMilli: 1000, reason: ' ')),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        adjustments.create(Adjustment(date: '2026-12-12', productId: plateId, qtyMilli: 0, reason: 'Other')),
        throwsA(isA<AppException>()),
      );
    });

    test('deleting an added-stock adjustment that was sold is refused', () async {
      final id = await adjustments.create(
        Adjustment(date: '2026-12-01', productId: plateId, qtyMilli: 3000, reason: 'Count correction'),
      );
      await sales.create(Sale(date: '2026-12-12', lines: [line(plateId, 8, rate: 6000)]));
      await expectLater(adjustments.delete(id), throwsA(isA<AppException>()));
      expect(await stock(plateId), 0);
    });
  });
}

extension on Product {
  Product copyWithId(int id) => Product(
        id: id,
        code: code,
        name: name,
        size: size,
        category: category,
        unit: unit,
        openingMilli: openingMilli,
        sellingPricePaise: sellingPricePaise,
        lowStockMilli: lowStockMilli,
        active: active,
      );
}
