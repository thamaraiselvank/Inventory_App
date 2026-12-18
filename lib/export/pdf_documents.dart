import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';

import '../core/dates.dart';
import '../core/money.dart';
import '../core/qty.dart';
import '../data/models.dart';
import '../data/report_repository.dart';
import '../l10n/l10n.dart';
import 'page_render.dart';
import 'report_export.dart';

const _black = Color(0xFF000000);
const _grey = Color(0xFF5F6368);
const _line = Color(0xFFBDBDBD);
const _shade = Color(0xFFEEF5F4);

/// Splits [items] into pages: [first] on page one, [rest] on each later page.
List<List<T>> _paginate<T>(List<T> items, int first, int rest) {
  final pages = <List<T>>[items.take(first).toList()];
  for (var i = first; i < items.length; i += rest) {
    pages.add(items.skip(i).take(rest).toList());
  }
  return pages;
}

// ---------------------------------------------------------------------------
// Report

/// The report as an A4 PDF: headline figures and a table of products.
Future<Uint8List> buildReportPdf(ReportExport d, AppLocalizations l) =>
    PdfPages.build(reportPages(d, l), PdfPageFormat.a4, title: d.fileName('pdf'));

/// The report's A4 pages as widgets.
List<Widget> reportPages(ReportExport d, AppLocalizations l) {
  final pages = _paginate(d.products, 24, 34);
  return [
    for (var i = 0; i < pages.length; i++)
      _ReportPage(data: d, l: l, rows: pages[i], first: i == 0, page: i + 1, pageCount: pages.length),
  ];
}

class _ReportPage extends StatelessWidget {
  const _ReportPage({
    required this.data,
    required this.l,
    required this.rows,
    required this.first,
    required this.page,
    required this.pageCount,
  });

  final ReportExport data;
  final AppLocalizations l;
  final List<ProductReportRow> rows;
  final bool first;
  final int page;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final s = data.summary;
    final shopName = data.shop?.name ?? l.appTitle;
    final shopNameTa = data.shop?.nameTa;
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (first) ...[
            Text(shopName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            if (shopNameTa != null)
              Text(shopNameTa, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${l.tabReports} · ${data.period(l)}', style: const TextStyle(fontSize: 12)),
            Text(l.reportCreatedOn(Dates.display(Dates.toStore(data.createdAt), l)),
                style: const TextStyle(fontSize: 9, color: _grey)),
            const SizedBox(height: 16),
            Row(
              children: [
                _Figure(label: l.sales, value: Money.format(s.salesPaise), detail: l.billCount(s.billCount)),
                _Figure(
                  label: l.profit,
                  value: Money.format(s.profitPaise),
                  detail: s.salesWithoutCostPaise > 0 ? l.excludesNoCost(Money.format(s.salesWithoutCostPaise)) : null,
                ),
                _Figure(label: l.purchases, value: Money.format(s.purchasesPaise), detail: l.billCount(s.purchaseCount)),
                _Figure(label: l.stockValueNow, value: Money.format(s.stockValuePaise)),
              ],
            ),
            const SizedBox(height: 18),
            Text(l.reportProducts, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
          ] else ...[
            Text('${data.shop?.oneLineName ?? shopName} · ${data.period(l)}', style: const TextStyle(fontSize: 10, color: _grey)),
            const SizedBox(height: 10),
          ],
          _tableRow(
            [l.product, l.colSoldQty, l.colSalesValue, l.profit, l.inStock],
            header: true,
          ),
          for (final r in rows)
            _tableRow([
              '${r.product.code} · ${r.product.displayName}',
              r.soldMilli == 0 ? '—' : l.qtyWithUnit(Qty.format(r.soldMilli), r.product.unit),
              r.soldPaise == 0 ? '—' : Money.format(r.soldPaise),
              r.profitPaise == null ? (r.soldMilli == 0 ? '—' : l.noCost) : Money.format(r.profitPaise!),
              l.qtyWithUnit(Qty.format(r.product.stockMilli), r.product.unit),
            ]),
          if (data.products.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.noProductsYet, style: const TextStyle(color: _grey)),
            ),
          const Spacer(),
          Text(
            l.pageOf(page, pageCount),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 8, color: _grey),
          ),
        ],
      ),
    );
  }

  static const _flex = [5, 2, 2, 2, 2];

  Widget _tableRow(List<String> cells, {bool header = false}) {
    return Container(
      height: 20,
      color: header ? _shade : null,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: header ? null : const BoxDecoration(border: Border(bottom: BorderSide(color: _line, width: 0.5))),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: Text(
                cells[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                style: TextStyle(fontSize: 9, fontWeight: header ? FontWeight.w700 : FontWeight.w400),
              ),
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(border: Border.all(color: _line, width: 0.7), borderRadius: BorderRadius.circular(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 8, color: _grey)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            Text(detail ?? '', maxLines: 2, style: const TextStyle(fontSize: 7, color: _grey)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sale bill

/// A simple A5 bill for one sale, with the shop's details at the top.
Future<Uint8List> buildBillPdf(Sale sale, Shop? shop, AppLocalizations l) =>
    PdfPages.build(billPages(sale, shop, l), PdfPageFormat.a5, title: billFileName(sale));

/// The bill's A5 pages as widgets.
List<Widget> billPages(Sale sale, Shop? shop, AppLocalizations l) {
  final pages = _paginate(sale.lines, 12, 16);
  return [
      for (var i = 0; i < pages.length; i++)
        _BillPage(
          sale: sale,
          shop: shop,
          l: l,
          lines: pages[i],
          firstIndex: i == 0 ? 0 : 12 + (i - 1) * 16,
          first: i == 0,
          last: i == pages.length - 1,
          page: i + 1,
          pageCount: pages.length,
        ),
  ];
}

/// "Bill-25.pdf", or the shop's own bill number when there is one.
String billFileName(Sale sale) {
  final no = (sale.billNo ?? '${sale.id}').replaceAll(RegExp(r'[^\w-]'), '_');
  return 'Bill-$no.pdf';
}

class _BillPage extends StatelessWidget {
  const _BillPage({
    required this.sale,
    required this.shop,
    required this.l,
    required this.lines,
    required this.firstIndex,
    required this.first,
    required this.last,
    required this.page,
    required this.pageCount,
  });

  final Sale sale;
  final Shop? shop;
  final AppLocalizations l;
  final List<SaleLine> lines;
  final int firstIndex;
  final bool first;
  final bool last;
  final int page;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final s = shop;
    final contact = [
      if (s?.phone != null) '${l.phone}: ${s!.phone}',
      if (s?.gstNo != null) '${l.gstNumber}: ${s!.gstNo}',
    ].join('   ');
    final billNo = sale.billNo ?? '${sale.id}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // English name on top, Tamil name (if given) below it.
          Text(s?.name ?? l.appTitle,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          if (s?.nameTa != null)
            Text(s!.nameTa!,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          if (s?.address != null)
            Text(s!.address!, textAlign: TextAlign.center, maxLines: 4, style: const TextStyle(fontSize: 9)),
          if (contact.isNotEmpty) Text(contact, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9)),
          const SizedBox(height: 10),
          const Divider(color: _black, thickness: 1, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(l.billNoValue(billNo), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
              ),
              Text(Dates.display(sale.date, l), style: const TextStyle(fontSize: 10)),
            ],
          ),
          if (first && (sale.customerName != null || sale.customerPhone != null))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${l.customer}: ${[sale.customerName, sale.customerPhone].whereType<String>().join(' · ')}',
                style: const TextStyle(fontSize: 10),
              ),
            ),
          const SizedBox(height: 10),
          _row(['#', l.colItemNo, l.item, l.colQty, l.colRate, l.amount], header: true),
          for (var i = 0; i < lines.length; i++)
            _row([
              '${firstIndex + i + 1}',
              lines[i].productItemNo ?? '',
              lines[i].productName ?? '',
              l.qtyWithUnit(Qty.format(lines[i].qtyMilli), lines[i].productUnit ?? StockUnit.piece),
              Money.format(lines[i].ratePaise),
              Money.format(lines[i].totalPaise),
            ]),
          const Spacer(),
          if (last) ...[
            const Divider(color: _black, thickness: 1, height: 1),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(l.itemCount(sale.lines.length), style: const TextStyle(fontSize: 10, color: _grey)),
                ),
                Text('${l.total}  ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                Text(Money.format(sale.totalPaise), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 14),
            Text(l.billThanks, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10)),
          ],
          if (pageCount > 1)
            Text(l.pageOf(page, pageCount), textAlign: TextAlign.end, style: const TextStyle(fontSize: 7, color: _grey)),
        ],
      ),
    );
  }

  static const _flex = [1, 2, 6, 3, 3, 3];

  Widget _row(List<String> cells, {bool header = false}) {
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: BoxDecoration(
        color: header ? _shade : null,
        border: header ? null : const Border(bottom: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: Text(
                cells[i],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: i <= 2 ? TextAlign.start : TextAlign.end,
                style: TextStyle(fontSize: 9, fontWeight: header ? FontWeight.w700 : FontWeight.w400),
              ),
            ),
        ],
      ),
    );
  }
}
