import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../core/dates.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'report_export.dart';

/// Builds the report as an Excel workbook with sheets for the summary,
/// products, sales, purchases and current stock. Amounts are numbers in
/// rupees and dates are real dates, so the owner can sort and total them.
Uint8List buildReportExcel(ReportExport d, AppLocalizations l) {
  final excel = Excel.createExcel();
  final summaryName = _sheetName(l.reportSummary);
  excel.rename(excel.getDefaultSheet()!, summaryName);
  final bold = CellStyle(bold: true);
  final header = CellStyle(bold: true, backgroundColorHex: ExcelColor.fromHexString('#E0F2F1'));

  Sheet sheet(String name, List<String> headers) {
    final s = excel[_sheetName(name)];
    s.appendRow([for (final h in headers) TextCellValue(h)]);
    for (var c = 0; c < headers.length; c++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = header;
    }
    return s;
  }

  // Summary.
  final summary = excel[summaryName];
  final s = d.summary;
  summary.appendRow([TextCellValue(d.shop?.oneLineName ?? l.appTitle)]);
  summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).cellStyle = CellStyle(bold: true, fontSize: 14);
  summary.appendRow([TextCellValue(l.reportPeriod), TextCellValue(d.period(l))]);
  summary.appendRow([TextCellValue(l.reportCreated), _date(Dates.toStore(d.createdAt))]);
  summary.appendRow([TextCellValue('')]); // blank line
  for (final (label, value) in [
    (l.sales, _money(s.salesPaise)),
    (l.billsLabel, IntCellValue(s.billCount)),
    (l.profit, _money(s.profitPaise)),
    if (s.salesWithoutCostPaise > 0) (l.salesWithNoCost, _money(s.salesWithoutCostPaise)),
    (l.purchases, _money(s.purchasesPaise)),
    (l.purchaseBills, IntCellValue(s.purchaseCount)),
    (l.stockValueNow, _money(s.stockValuePaise)),
  ]) {
    summary.appendRow([TextCellValue(label), value]);
    summary.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: summary.maxRows - 1)).cellStyle = bold;
  }
  summary.setColumnWidth(0, 28);
  summary.setColumnWidth(1, 40);

  // Products: bought, sold and profit in the period.
  final products = sheet(l.reportProducts, [
    l.colCode, l.product, l.category, l.colUnit, l.colBoughtQty, l.colBoughtValue,
    l.colSoldQty, l.colSalesValue, l.averageCost, l.profit,
  ]);
  for (final r in d.products) {
    products.appendRow([
      TextCellValue(r.product.code),
      TextCellValue(r.product.displayName),
      _text(r.product.category),
      TextCellValue(l.unitShort(r.product.unit)),
      _qty(r.boughtMilli),
      _money(r.boughtPaise),
      _qty(r.soldMilli),
      _money(r.soldPaise),
      r.avgCostPaise == null ? null : _money(r.avgCostPaise!),
      r.profitPaise == null ? null : _money(r.profitPaise!),
    ]);
  }

  // Sales: one row per item sold.
  final sales = sheet(l.sales, [
    l.dateLabel, l.colSaleNo, l.billNoLabel, l.customerName, l.colCode, l.product,
    l.colQty, l.colUnit, l.colRate, l.amount,
  ]);
  for (final r in d.sales) {
    sales.appendRow([
      _date(r.date),
      IntCellValue(r.saleId),
      _text(r.billNo),
      _text(r.customer),
      TextCellValue(r.code),
      TextCellValue(r.product),
      _qty(r.qtyMilli),
      TextCellValue(l.unitShort(r.unit)),
      _money(r.ratePaise),
      _money(r.totalPaise),
    ]);
  }

  // Purchases: one row per item bought.
  final purchases = sheet(l.purchases, [
    l.dateLabel, l.supplier, l.billNoLabel, l.colCode, l.product, l.colQty, l.colUnit,
    l.colWeightKg, l.colRate, l.colRatePer, l.totalCost,
  ]);
  for (final r in d.purchases) {
    purchases.appendRow([
      _date(r.date),
      TextCellValue(r.supplier),
      _text(r.billNo),
      TextCellValue(r.code),
      TextCellValue(r.product),
      _qty(r.qtyMilli),
      TextCellValue(l.unitShort(r.unit)),
      r.weightMilli == null ? null : _qty(r.weightMilli!),
      _money(r.ratePaise),
      TextCellValue(r.priceBasis == PriceBasis.kg ? l.unitKg : l.unitOne(r.unit)),
      _money(r.totalPaise),
    ]);
  }

  // Stock today, valued at average cost.
  final stock = sheet(l.reportStockNow, [
    l.colCode, l.product, l.category, l.inStock, l.colUnit, l.averageCost, l.stockValue, l.lowStockAlert,
  ]);
  for (final r in [...d.products]..sort((a, b) => a.product.code.compareTo(b.product.code))) {
    final p = r.product;
    stock.appendRow([
      TextCellValue(p.code),
      TextCellValue(p.displayName),
      _text(p.category),
      _qty(p.stockMilli),
      TextCellValue(l.unitShort(p.unit)),
      r.avgCostPaise == null ? null : _money(r.avgCostPaise!),
      r.stockValuePaise == null ? null : _money(r.stockValuePaise!),
      p.lowStockMilli == null ? null : _qty(p.lowStockMilli!),
    ]);
  }

  for (final s in [products, sales, purchases, stock]) {
    for (var c = 0; c < s.maxColumns; c++) {
      s.setColumnAutoFit(c);
    }
  }
  excel.setDefaultSheet(summaryName);
  return Uint8List.fromList(excel.encode()!);
}

/// Excel sheet names: at most 31 characters, none of []:*?/\
String _sheetName(String name) {
  final clean = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  return clean.length <= 31 ? clean : clean.substring(0, 31);
}

CellValue? _text(String? s) => s == null ? null : TextCellValue(s);

/// Rupees as a number, e.g. 18050 paise -> 180.5.
CellValue _money(int paise) => paise % 100 == 0 ? IntCellValue(paise ~/ 100) : DoubleCellValue(paise / 100);

CellValue _qty(int milli) => milli % 1000 == 0 ? IntCellValue(milli ~/ 1000) : DoubleCellValue(milli / 1000);

CellValue _date(String stored) {
  final d = Dates.fromStore(stored);
  return DateCellValue(year: d.year, month: d.month, day: d.day);
}
