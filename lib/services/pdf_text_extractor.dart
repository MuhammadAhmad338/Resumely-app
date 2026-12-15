import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

/// Reads the text layer of a PDF on the device (no network).
///
/// Returns an empty string for scanned/image-only PDFs, which have no text.
Future<String> extractPdfText(Uint8List bytes) async {
  await _init();
  final document = await PdfDocument.openData(bytes);
  try {
    final pages = <String>[];
    for (final page in document.pages) {
      final text = await page.loadStructuredText(ensureLoaded: true);
      pages.add(text.fullText);
    }
    return pages.join('\n\n').trim();
  } finally {
    await document.dispose();
  }
}

Future<void>? _initialized;
Future<void> _init() => _initialized ??= pdfrxFlutterInitialize();
