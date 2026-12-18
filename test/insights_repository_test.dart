import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/data/adjustment_repository.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/insights_repository.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/data/product_repository.dart';
import 'package:inventory_app/data/purchase_repository.dart';
import 'package:inventory_app/data/sale_repository.dart';
import 'package:inventory_app/data/supplier_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late InsightsRepository insights;
  late PurchaseRepository purchases;
  late SaleRepository sales;
  late int tiffinId;
  late int murugan;
  late int kumar;

  setUp(() async {
    db = await openTestDatabase();
    insights = InsightsRepository(db.db);
    purchases = PurchaseRepository(db.db);
    sales = SaleRepository(db.db);
    tiffinId = await ProductRepository(db.db).insert(
      const Product(code: 'TB-01', name: 'Tiffin Box', openingMilli: 2000),
    );
    final suppliers = SupplierRepository(db.db);
    murugan = await suppliers.insert(const Supplier(name: 'Sri Murugan Steels'));
    kumar = await suppliers.insert(const Supplier(name: 'Kumar Traders'));
  });

  tearDown(() => db.close());

  Future<void> buy(String date, int supplier, int qty, int rate) => purchases.create(Purchase(
        date: date,
        supplierId: supplier,
        lines: [PurchaseLine(productId: tiffinId, qtyMilli: qty * 1000, ratePaise: rate, totalPaise: rate * qty)],
      ));

  Future<void> sell(String date, int qty, int rate, {String? customer}) => sales.create(Sale(
        date: date,
        customerName: customer,
        lines: [SaleLine(productId: tiffinId, qtyMilli: qty * 1000, ratePaise: rate, totalPaise: rate * qty)],
      ));

  test('history lists every movement newest first with running stock', () async {
    await buy('2026-12-01', murugan, 10, 18000);
    await sell('2026-12-03', 4, 25000, customer: 'Ravi');
    await AdjustmentRepository(db.db).create(
      Adjustment(date: '2026-12-04', productId: tiffinId, qtyMilli: -1000, reason: 'Damaged'),
    );
    await buy('2026-12-05', kumar, 5, 19000);

    final h = await insights.history(tiffinId);
    expect(h.map((e) => e.kind), [
      HistoryKind.purchase,
      HistoryKind.adjustment,
      HistoryKind.sale,
      HistoryKind.purchase,
    ]);
    expect(h.map((e) => e.qtyMilli), [5000, -1000, -4000, 10000]);
    // Opening 2 -> +10 = 12 -> -4 = 8 -> -1 = 7 -> +5 = 12
    expect(h.map((e) => e.balanceMilli), [12000, 7000, 8000, 12000]);
    expect(h.first.party, 'Kumar Traders');
    expect(h[2].party, 'Ravi');
    expect(h[1].reason, 'Damaged');
  });

  test('same-day purchase is listed before the sale it supplied', () async {
    await sell('2026-12-01', 2, 25000); // uses opening stock
    await buy('2026-12-02', murugan, 3, 18000);
    await sell('2026-12-02', 3, 25000);
    final h = await insights.history(tiffinId);
    // Oldest -> newest: sale(0), purchase(3), sale(0). Never negative.
    expect(h.reversed.map((e) => e.balanceMilli), [0, 3000, 0]);
  });

  test('stats give average cost, last purchase and totals', () async {
    await buy('2026-11-01', murugan, 10, 18000);
    await buy('2026-12-01', kumar, 10, 20000);
    await sell('2026-12-02', 5, 25000);

    final s = await insights.stats(tiffinId);
    expect(s.purchasedMilli, 20000);
    expect(s.purchasedPaise, 380000);
    expect(s.avgCostPaise, 19000);
    expect(s.lastPurchaseSupplier, 'Kumar Traders');
    expect(s.lastPurchaseCostPaise, 20000);
    expect(s.lastPurchaseDate, '2026-12-01');
    expect(s.soldMilli, 5000);
    expect(s.avgSalePaise, 25000);
    expect(s.lastSaleDate, '2026-12-02');
  });

  test('last purchase rate keeps the price basis of the latest bill', () async {
    expect(await insights.lastPurchaseRate(tiffinId), isNull);
    await buy('2026-11-01', murugan, 10, 18000);
    // 10 pieces weighing 4 kg at ₹450 per kg = ₹1,800, so ₹180 a piece.
    await purchases.create(Purchase(date: '2026-12-01', supplierId: kumar, lines: [
      PurchaseLine(productId: tiffinId, qtyMilli: 10000, priceBasis: PriceBasis.kg,
          weightMilli: 4000, ratePaise: 45000, totalPaise: 180000),
    ]));
    final r = (await insights.lastPurchaseRate(tiffinId))!;
    expect(r.date, '2026-12-01');
    expect(r.basis, PriceBasis.kg);
    expect(r.ratePaise, 45000);
    expect(r.costPerUnitPaise, 18000);
  });

  test('a product never bought has no average cost', () async {
    final s = await insights.stats(tiffinId);
    expect(s.avgCostPaise, isNull);
    expect(s.lastPurchaseDate, isNull);
  });

  test('price trend gives cost per unit per purchase, oldest first', () async {
    await buy('2026-12-01', kumar, 10, 20000);
    await buy('2026-11-01', murugan, 10, 18000);
    // Per-kg purchase: 4.5 kg x ₹400 for 10 pieces = ₹180 each.
    await purchases.create(Purchase(date: '2026-12-10', supplierId: murugan, lines: [
      PurchaseLine(
        productId: tiffinId,
        qtyMilli: 10000,
        priceBasis: PriceBasis.kg,
        weightMilli: 4500,
        ratePaise: 40000,
        totalPaise: 180000,
      ),
    ]));
    final t = await insights.priceTrend(tiffinId);
    expect(t.map((p) => p.costPerUnitPaise), [18000, 20000, 18000]);
    expect(t.first.supplier, 'Sri Murugan Steels');
  });

  test('dashboard totals today and this month', () async {
    final today = Dates.today();
    await buy(today, murugan, 10, 18000);
    await sell(today, 2, 25000);
    await sell(today, 1, 25000);
    final d = await insights.dashboard();
    expect(d.todaySalesPaise, 75000);
    expect(d.todayBills, 2);
    expect(d.monthSalesPaise, 75000);
    expect(d.monthPurchasesPaise, 180000);
  });
}
