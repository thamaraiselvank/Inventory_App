import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/purchase_repository.dart';
import 'package:inventory_app/data/report_repository.dart';
import 'package:inventory_app/data/sale_repository.dart';
import 'package:inventory_app/data/supplier_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late ReportRepository reports;
  late PurchaseRepository purchases;
  late SaleRepository sales;
  late ProductRepository products;
  late int tiffinId;
  late int plateId;
  late int cookerId;
  late int murugan;
  late int kumar;

  const dec = DateRange('2026-12-01', '2026-12-31', 'Dec');

  setUp(() async {
    db = await openTestDatabase();
    reports = ReportRepository(db.db);
    purchases = PurchaseRepository(db.db);
    sales = SaleRepository(db.db);
    products = ProductRepository(db.db);
    tiffinId = await products.insert(const Product(code: 'TB-01', name: 'Tiffin Box'));
    // Plate: only opening stock, never bought in the app -> cost unknown.
    plateId = await products.insert(const Product(code: 'PL-10', name: 'Plate', openingMilli: 10000));
    cookerId = await products.insert(const Product(code: 'CK-05', name: 'Cooker'));
    final suppliers = SupplierRepository(db.db);
    murugan = await suppliers.insert(const Supplier(name: 'Sri Murugan Steels'));
    kumar = await suppliers.insert(const Supplier(name: 'Kumar Traders'));

    Future<void> buy(String date, int supplier, int product, int qty, int rate) => purchases.create(Purchase(
          date: date,
          supplierId: supplier,
          lines: [PurchaseLine(productId: product, qtyMilli: qty * 1000, ratePaise: rate, totalPaise: qty * rate)],
        ));

    // Tiffin: 10 @ ₹180 in Nov, 10 @ ₹200 in Dec -> average cost ₹190.
    await buy('2026-11-20', murugan, tiffinId, 10, 18000);
    await buy('2026-12-02', kumar, tiffinId, 10, 20000);
    // Cooker: 5 @ ₹900 in Dec.
    await buy('2026-12-03', murugan, cookerId, 5, 90000);
  });

  tearDown(() => db.close());

  Future<void> sell(String date, List<(int, int, int)> lines) => sales.create(Sale(
        date: date,
        lines: [
          for (final (id, qty, rate) in lines)
            SaleLine(productId: id, qtyMilli: qty * 1000, ratePaise: rate, totalPaise: qty * rate),
        ],
      ));

  test('product report: bought and sold in range, profit at average cost', () async {
    await sell('2026-11-25', [(tiffinId, 2, 25000)]);
    await sell('2026-12-05', [(tiffinId, 4, 25000), (plateId, 3, 6000)]);
    await sell('2026-12-06', [(cookerId, 1, 85000)]);

    final rows = await reports.products(dec);
    final tiffin = rows.firstWhere((r) => r.product.id == tiffinId);
    expect(tiffin.boughtMilli, 10000, reason: 'only December purchases');
    expect(tiffin.boughtPaise, 200000);
    expect(tiffin.soldMilli, 4000);
    expect(tiffin.soldPaise, 100000);
    expect(tiffin.avgCostPaise, 19000);
    expect(tiffin.profitPaise, 100000 - 4 * 19000);
    expect(tiffin.product.stockMilli, 14000);
    expect(tiffin.stockValuePaise, 14 * 19000);

    final plate = rows.firstWhere((r) => r.product.id == plateId);
    expect(plate.avgCostPaise, isNull);
    expect(plate.profitPaise, isNull);

    final cooker = rows.firstWhere((r) => r.product.id == cookerId);
    expect(cooker.profitPaise, -5000, reason: 'sold below cost is a loss');

    expect(rows.first.product.id, tiffinId, reason: 'sorted by sales value');
  });

  test('summary totals sales, purchases, profit and stock value', () async {
    await sell('2026-12-05', [(tiffinId, 4, 25000), (plateId, 3, 6000)]);
    await sell('2026-12-06', [(cookerId, 1, 85000)]);
    final s = await reports.summary(dec);
    expect(s.salesPaise, 100000 + 18000 + 85000);
    expect(s.billCount, 2);
    expect(s.purchasesPaise, 200000 + 450000);
    expect(s.purchaseCount, 2);
    expect(s.profitPaise, (100000 - 76000) + (85000 - 90000));
    expect(s.salesWithoutCostPaise, 18000);
    // Stock now: tiffin 16 x 190, cooker 4 x 900; plate has no cost.
    expect(s.stockValuePaise, 16 * 19000 + 4 * 90000);
    expect(s.productsWithoutCost, 1);
  });

  test('sales over time: daily buckets with empty days as zero', () async {
    await sell('2026-12-05', [(tiffinId, 1, 25000)]);
    await sell('2026-12-05', [(tiffinId, 1, 25000)]);
    await sell('2026-12-07', [(tiffinId, 1, 25000)]);
    final b = await reports.salesOverTime(const DateRange('2026-12-04', '2026-12-08', 'x'));
    expect(b.map((x) => x.start), ['2026-12-04', '2026-12-05', '2026-12-06', '2026-12-07', '2026-12-08']);
    expect(b.map((x) => x.totalPaise), [0, 50000, 0, 25000, 0]);
    expect(b.every((x) => !x.monthly), isTrue);
  });

  test('sales over time: long ranges use monthly buckets', () async {
    await sell('2026-11-25', [(tiffinId, 1, 25000)]);
    await sell('2026-12-05', [(tiffinId, 2, 25000)]);
    final b = await reports.salesOverTime(const DateRange('2026-09-15', '2026-12-31', 'x'));
    expect(b.map((x) => x.start), ['2026-09-01', '2026-10-01', '2026-11-01', '2026-12-01']);
    expect(b.map((x) => x.totalPaise), [0, 0, 25000, 50000]);
    expect(b.first.monthly, isTrue);
  });

  test('slow movers: in stock and not sold recently, never-sold first', () async {
    final today = DateTime.now();
    String daysAgo(int d) => Dates.toStore(today.subtract(Duration(days: d)));
    // Tiffin bought 100 days ago and sold 40 days ago, cooker sold 5 days
    // ago, plate never sold.
    await purchases.create(Purchase(date: daysAgo(100), supplierId: murugan, lines: [
      PurchaseLine(productId: tiffinId, qtyMilli: 5000, ratePaise: 18000, totalPaise: 90000),
    ]));
    await sell(daysAgo(40), [(tiffinId, 1, 25000)]);
    await sell(daysAgo(5), [(cookerId, 1, 95000)]);
    final slow = await reports.slowMovers(30);
    expect(slow.map((m) => m.product.code), ['PL-10', 'TB-01']);
    expect(slow.first.daysSinceSale, isNull);
    expect(slow.last.daysSinceSale, 40);
    expect((await reports.slowMovers(60)).map((m) => m.product.code), ['PL-10']);
  });

  test('suppliers: purchase totals in range, largest first', () async {
    final s = await reports.suppliers(dec);
    expect(s.map((x) => x.name), ['Sri Murugan Steels', 'Kumar Traders']);
    expect(s.first.totalPaise, 450000);
    expect(s.last.totalPaise, 200000);
    final all = await reports.suppliers(DateRange.all);
    expect(all.first.totalPaise, 450000 + 180000);
    expect(all.first.purchaseCount, 2);
  });
}
