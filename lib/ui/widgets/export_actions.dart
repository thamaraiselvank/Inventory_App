import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/dates.dart';
import '../../data/models.dart';
import '../../export/excel_report.dart';
import '../../export/pdf_documents.dart';
import '../../export/report_export.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import 'common.dart';

/// One choice in an action sheet.
class _Choice {
  const _Choice(this.icon, this.title, this.subtitle, this.run);

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() run;
}

Future<void> _chooseAndRun(BuildContext context, String title, List<_Choice> choices) async {
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
          ),
          for (final c in choices)
            ListTile(
              leading: Icon(c.icon),
              title: Text(c.title),
              subtitle: Text(c.subtitle),
              onTap: () => Navigator.pop(ctx, c),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  // Building a PDF takes a moment; say so, so the tap doesn't feel lost.
  showMessage(context, context.l10n.preparing);
  try {
    await choice.run();
  } catch (e) {
    if (context.mounted) showError(context, e);
  } finally {
    if (context.mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}

Future<void> _shareFile(Uint8List bytes, String name, String mimeType, String subject) async {
  final file = File(p.join((await getTemporaryDirectory()).path, name));
  await file.writeAsBytes(bytes);
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: mimeType)], subject: subject));
}

/// Asks Excel or PDF, then builds the report for [range] and opens the
/// share sheet (WhatsApp, Drive, email, Files…).
Future<void> exportReport(BuildContext context, DateRange range) {
  final store = context.read<AppStore>();
  final l = context.l10n;
  Future<void> run(bool excel) async {
    final data = await ReportExport.load(store, range);
    final subject = '${store.shop?.oneLineName ?? l.appTitle} · ${l.tabReports} · ${data.period(l)}';
    if (excel) {
      await _shareFile(
        buildReportExcel(data, l),
        data.fileName('xlsx'),
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        subject,
      );
    } else {
      await _shareFile(await buildReportPdf(data, l), data.fileName('pdf'), 'application/pdf', subject);
    }
  }

  return _chooseAndRun(context, l.exportReport, [
    _Choice(Icons.table_chart_outlined, l.exportExcel, l.exportExcelHint, () => run(true)),
    _Choice(Icons.picture_as_pdf_outlined, l.exportPdf, l.exportPdfHint, () => run(false)),
  ]);
}

/// Print or send the bill for [sale].
Future<void> billActions(BuildContext context, Sale sale) {
  final shop = context.read<AppStore>().shop;
  final l = context.l10n;
  return _chooseAndRun(context, l.bill, [
    _Choice(Icons.print_outlined, l.printBill, l.printBillHint, () async {
      final bytes = await buildBillPdf(sale, shop, l);
      await Printing.layoutPdf(onLayout: (_) async => bytes, name: billFileName(sale), format: PdfPageFormat.a5);
    }),
    _Choice(Icons.share_outlined, l.shareBill, l.shareBillHint, () async {
      final bytes = await buildBillPdf(sale, shop, l);
      final subject = '${shop?.oneLineName ?? l.appTitle} · ${l.billNoValue(sale.billNo ?? '${sale.id}')} · '
          '${Dates.display(sale.date, l)}';
      await _shareFile(bytes, billFileName(sale), 'application/pdf', subject);
    }),
  ]);
}
