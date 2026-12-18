import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/export/excel_report.dart';
import 'package:inventory_app/export/pdf_documents.dart';
import 'package:inventory_app/export/report_export.dart';
import 'package:inventory_app/l10n/l10n.dart';
import 'package:inventory_app/state/app_store.dart';
import 'package:material_ui/material_ui.dart' show Center, Directionality, Locale, SizedBox, TextDirection;

import 'helpers.dart';

final tamil = lookupAppLocalizations(const Locale('ta'));

/// Number of pages in a PDF built by the `pdf` package.
int pageCount(Uint8List pdf) => RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(pdf)).length;

/// Cell values of one row, without trailing empty cells.
List<Object?> rowValues(Sheet sheet, int row) {
  final values = [
      for (final c in sheet.row(row))
        switch (c?.value) {
          TextCellValue(:final value) => value.toString(),
          IntCellValue(:final value) => value,
          DoubleCellValue(:final value) => value,
          DateCellValue(:final year, :final month, :final day) => DateTime(year, month, day),
          null => null,
          final other => other.toString(),
        },
    ];
  while (values.isNotEmpty && values.last == null) {
    values.removeLast();
  }
  return values;
}

void main() {
  late AppDatabase db;
  late AppStore store;
  const dec = DateRange('2026-12-01', '2026-12-31');

  // The app loads Tamil date names in main(); tests do it here.
  setUpAll(initializeDateFormatting);

  setUp(() async {
    db = await openTestDatabase();
    store = AppStore(db);
    await store.load();
    await store.saveShop(const Shop(name: 'ஸ்ரீ லட்சுமி பாத்திரக் கடை', phone: '98400 12345', gstNo: '33ABCDE1234F1Z5'));
    final tiffin = await store.products.insert(const Product(code: 'TB-01', name: 'டிபன் பாக்ஸ்', size: '3 அடுக்கு'));
    final plate = await store.products.insert(const Product(code: 'PL-10', name: 'Plate', unit: StockUnit.dozen, openingMilli: 4000));
    final kumar = await store.suppliers.insert(const Supplier(name: 'Kumar Traders'));
    await store.purchases.create(Purchase(date: '2026-12-10', supplierId: kumar, billNo: 'K-77', lines: [
      PurchaseLine(productId: tiffin, qtyMilli: 20000, ratePaise: 18000, totalPaise: 360000),
      PurchaseLine(productId: plate, qtyMilli: 2000, priceBasis: PriceBasis.kg, weightMilli: 4500, ratePaise: 30050, totalPaise: 135225),
    ]));
    await store.sales.create(Sale(date: '2026-12-12', customerName: 'ரமேஷ்', billNo: 'B-1', lines: [
      SaleLine(productId: tiffin, qtyMilli: 2000, ratePaise: 25000, totalPaise: 48000),
      SaleLine(productId: plate, qtyMilli: 1000, ratePaise: 90000, totalPaise: 90000),
    ]));
    // Outside the range: must not be exported.
    await store.sales.create(Sale(date: '2026-11-30', lines: [
      SaleLine(productId: plate, qtyMilli: 1000, ratePaise: 90000, totalPaise: 90000),
    ]));
  });

  tearDown(() => db.close());

  test('Excel report has summary, products, sales, purchases and stock sheets', () async {
    final data = await ReportExport.load(store, dec);
    final excel = Excel.decodeBytes(buildReportExcel(data, english));

    expect(excel.tables.keys, ['Summary', 'Products', 'Sales', 'Purchases', 'Stock now']);
    expect(excel.getDefaultSheet(), 'Summary');

    final summary = excel['Summary'];
    expect(rowValues(summary, 0), ['ஸ்ரீ லட்சுமி பாத்திரக் கடை']);
    expect(rowValues(summary, 1), ['Period', '1 Dec 2026 – 31 Dec 2026']);
    expect(rowValues(summary, 3), ['']);
    expect(rowValues(summary, 4), ['Sales', 1380], reason: '480 + 900, not the November sale');
    expect(rowValues(summary, 5), ['Bills', 1]);

    final sales = excel['Sales'];
    expect(sales.maxRows, 3, reason: 'header + 2 lines');
    expect(rowValues(sales, 0).first, 'Date');
    expect(rowValues(sales, 1), [
      DateTime(2026, 12, 12), 1, 'B-1', 'ரமேஷ்', 'TB-01', 'டிபன் பாக்ஸ் (3 அடுக்கு)', 2, 'pcs', 250, 480,
    ]);

    final purchases = excel['Purchases'];
    expect(rowValues(purchases, 2), [
      DateTime(2026, 12, 10), 'Kumar Traders', 'K-77', 'PL-10', 'Plate', 2, 'dozen', 4.5, 300.5, 'kg', 1352.25,
    ]);

    final stock = excel['Stock now'];
    expect(rowValues(stock, 1).take(5), ['PL-10', 'Plate', null, 4, 'dozen'], reason: 'stock today: 4 + 2 - 1 (Dec) - 1 (Nov)');
    expect(rowValues(stock, 2).take(5), ['TB-01', 'டிபன் பாக்ஸ் (3 அடுக்கு)', null, 18, 'pcs']);
  });

  test('Excel headers and sheet names follow the app language', () async {
    final data = await ReportExport.load(store, dec);
    final excel = Excel.decodeBytes(buildReportExcel(data, tamil));
    expect(excel.tables.keys, ['சுருக்கம்', 'பொருட்கள்', 'விற்பனைகள்', 'கொள்முதல்கள்', 'தற்போதைய இருப்பு']);
    expect(rowValues(excel['விற்பனைகள்'], 0).first, 'தேதி');
  });

  test('export file names carry the period', () async {
    final data = await ReportExport.load(store, dec);
    expect(data.fileName('xlsx'), 'Stockora-report-2026-12-01-to-2026-12-31.xlsx');
    final all = await ReportExport.load(store, DateRange.all);
    expect(all.fileName('pdf'), 'Stockora-report-start-to-${Dates.today()}.pdf');
    expect(all.period(english), 'All time');
  });

  testWidgets('bill shows the English and Tamil shop names and each product number', (tester) async {
    const shop = Shop(name: 'Sri Lakshmi Vessels', nameTa: 'ஸ்ரீ லட்சுமி பாத்திரக் கடை');
    const sale = Sale(id: 3, date: '2026-12-12', lines: [
      SaleLine(productId: 1, qtyMilli: 2000, ratePaise: 25000, totalPaise: 50000,
          productName: 'Tiffin Box', productItemNo: '12', productUnit: StockUnit.piece),
    ]);
    final l = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 420, height: 595, child: billPages(sale, shop, l).single)),
    ));
    final english = tester.getTopLeft(find.text('Sri Lakshmi Vessels'));
    final tamilName = tester.getTopLeft(find.text('ஸ்ரீ லட்சுமி பாத்திரக் கடை'));
    expect(tamilName.dy, greaterThan(english.dy), reason: 'Tamil name is below the English name');
    expect(find.text(l.colItemNo), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  test('bill file name uses the bill number, made safe for a file name', () {
    expect(billFileName(const Sale(id: 25, date: '2026-12-12')), 'Bill-25.pdf');
    expect(billFileName(const Sale(id: 25, date: '2026-12-12', billNo: 'A/12 x')), 'Bill-A_12_x.pdf');
  });

  testWidgets('report PDF is built, one page per 24-34 products', (tester) async {
    await tester.runAsync(() async {
      final data = await ReportExport.load(store, dec);
      final pdf = await buildReportPdf(data, english);
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(pageCount(pdf), 1);

      for (var i = 0; i < 40; i++) {
        await store.products.insert(Product(code: 'X-$i', name: 'Item $i'));
      }
      final big = await ReportExport.load(store, dec);
      expect(pageCount(await buildReportPdf(big, tamil)), 2, reason: '42 products: 24 + 18');
    });
  });

  testWidgets('bill PDF spreads many items over pages', (tester) async {
    await tester.runAsync(() async {
      final sale = (await store.sales.get(1))!;
      final pdf = await buildBillPdf(sale, store.shop, tamil);
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(pageCount(pdf), 1);

      final long = Sale(id: 9, date: '2026-12-12', lines: [
        for (var i = 0; i < 30; i++)
          SaleLine(productId: 1, qtyMilli: 1000, ratePaise: 100, totalPaise: 100, productName: 'Item $i'),
      ]);
      expect(pageCount(await buildBillPdf(long, store.shop, english)), 3, reason: '12 + 16 + 2');
    });
  });
}
