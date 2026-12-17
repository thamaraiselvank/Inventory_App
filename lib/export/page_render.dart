import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds PDFs from Flutter widgets.
///
/// Each page is drawn by Flutter and placed in the PDF as an image. The
/// `pdf` package cannot lay out Tamil script correctly, but Flutter can, so
/// Tamil product and shop names print the same as on screen.
class PdfPages {
  PdfPages._();

  /// Pixels per PDF point: 3 gives about 216 dpi, sharp enough to print.
  static const double pixelRatio = 3;

  /// Draws [page] at [format]'s size and returns PNG bytes.
  static Future<Uint8List> renderPage(Widget page, PdfPageFormat format) async {
    final size = Size(format.width, format.height);
    final boundary = RenderRepaintBoundary();
    final renderView = RenderView(
      view: ui.PlatformDispatcher.instance.implicitView ?? ui.PlatformDispatcher.instance.views.first,
      child: RenderPositionedBox(alignment: Alignment.center, child: boundary),
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(size),
        physicalConstraints: BoxConstraints.tight(size * pixelRatio),
        devicePixelRatio: pixelRatio,
      ),
    );
    final pipelineOwner = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();
    final buildOwner = BuildOwner(focusManager: FocusManager());
    final root = RenderObjectToWidgetAdapter<RenderBox>(
      container: boundary,
      child: MediaQuery(
        data: MediaQueryData(size: size, devicePixelRatio: pixelRatio),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(color: Color(0xFF000000), fontSize: 10, height: 1.3),
            child: ColoredBox(color: const Color(0xFFFFFFFF), child: page),
          ),
        ),
      ),
    ).attachToRenderTree(buildOwner);
    buildOwner.buildScope(root);
    buildOwner.finalizeTree();
    pipelineOwner.flushLayout();
    pipelineOwner.flushCompositingBits();
    pipelineOwner.flushPaint();
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  /// A PDF with one full-page image per widget in [pages].
  static Future<Uint8List> build(List<Widget> pages, PdfPageFormat format, {required String title}) async {
    final doc = pw.Document(title: title, creator: 'Shop Stock');
    for (final page in pages) {
      final png = await renderPage(page, format);
      doc.addPage(pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill),
      ));
    }
    return doc.save();
  }
}
