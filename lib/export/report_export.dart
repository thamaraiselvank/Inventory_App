import '../core/dates.dart';
import '../data/models.dart';
import '../data/report_repository.dart';
import '../l10n/l10n.dart';
import '../state/app_store.dart';

/// Everything an exported report shows for one date range.
class ReportExport {
  const ReportExport({
    required this.shop,
    required this.range,
    required this.createdAt,
    required this.summary,
    required this.products,
    required this.sales,
    required this.purchases,
    required this.suppliers,
  });

  final Shop? shop;
  final DateRange range;
  final DateTime createdAt;
  final ReportSummary summary;

  /// All products, best selling first.
  final List<ProductReportRow> products;
  final List<SaleLineRow> sales;
  final List<PurchaseLineRow> purchases;
  final List<SupplierTotal> suppliers;

  static Future<ReportExport> load(AppStore store, DateRange range) async {
    final products = await store.reports.products(range)
      ..sort((a, b) {
        final bySales = b.soldPaise.compareTo(a.soldPaise);
        return bySales != 0 ? bySales : a.product.displayName.compareTo(b.product.displayName);
      });
    return ReportExport(
      shop: store.shop,
      range: range,
      createdAt: DateTime.now(),
      summary: await store.reports.summary(range),
      products: products,
      sales: await store.reports.saleLines(range),
      purchases: await store.reports.purchaseLines(range),
      suppliers: await store.reports.suppliers(range),
    );
  }

  /// "This month (1 Dec 2026 – 17 Dec 2026)", or "All time".
  String period(AppLocalizations l) {
    final label = range.label(l);
    if (range.from == null && range.to == null) return label;
    final from = range.from == null ? '…' : Dates.display(range.from!, l);
    final to = range.to == null ? '…' : Dates.display(range.to!, l);
    final dates = from == to ? from : '$from – $to';
    return range.kind == DateRangeKind.custom ? dates : '$label ($dates)';
  }

  /// "ShopStock-report-2026-12-01-to-2026-12-17.xlsx".
  String fileName(String extension) {
    final from = range.from ?? 'start';
    final to = range.to ?? Dates.toStore(createdAt);
    return 'ShopStock-report-$from-to-$to.$extension';
  }
}
