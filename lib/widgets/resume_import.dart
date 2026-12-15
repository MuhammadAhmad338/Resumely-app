import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/pdf_text_extractor.dart';
import '../services/resume_import_service.dart';
import '../services/telemetry.dart';
import '../state/cv_controller.dart';

/// "Already have a CV?" card shown at the top of the Personal step.
class ImportCvCard extends StatelessWidget {
  const ImportCvCard({super.key, required this.controller});
  final CvController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primary.withValues(alpha: .15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.fileUp, size: 19, color: colors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Already have a CV?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 2),
                Text(
                  'Import a PDF, Word file or photo and we’ll fill in every section.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B6980)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => ResumeImport.start(context, controller),
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}

class ResumeImport {
  /// Pick a resume file, confirm, read it with AI and load it into the editor.
  static Future<void> start(
    BuildContext context,
    CvController controller, {
    ResumeImportService? service,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final importer = service ?? ResumeImportService(pdfText: extractPdfText);

    final List<PlatformFile> files;
    try {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ResumeImportService.supportedExtensions,
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Couldn't open the file picker: $e")),
      );
      return;
    }
    if (files.isEmpty || !context.mounted) return;
    final file = files.first;
    final fileType = (file.extension ?? 'unknown').toLowerCase();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import this CV?'),
        content: Text(
          'We’ll read “${file.name}” and fill in every section. '
          'This replaces what’s in the editor now.\n\n'
          'Your file is sent to Google Gemini to be read.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: _ReadingDialog()),
    );

    try {
      final bytes = await file.readAsBytes();
      final result = await importer.parse(bytes, file.name);
      navigator.pop();
      controller.replaceData(result.data);
      Telemetry.log('import_cv', {
        'file_type': fileType,
        'method': result.method.name,
      });
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            result.method == ImportMethod.ai
                ? 'CV imported. Check each section and fix anything we missed.'
                : 'CV imported with basic reading (smart reading was '
                      'unavailable). Please check Experience and Education.',
          ),
        ),
      );
    } on ResumeImportException catch (e) {
      navigator.pop();
      Telemetry.log('import_cv_failed', {'file_type': fileType});
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (error, stack) {
      navigator.pop();
      Telemetry.log('import_cv_failed', {'file_type': fileType});
      Telemetry.recordError(error, stack, reason: 'import_cv ($fileType)');
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong while reading your CV. '
            'Check your connection and try again.',
          ),
        ),
      );
    }
  }
}

class _ReadingDialog extends StatelessWidget {
  const _ReadingDialog();

  @override
  Widget build(BuildContext context) => const AlertDialog(
    content: Row(
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        SizedBox(width: 18),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reading your CV…',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 3),
              Text(
                'This usually takes under a minute.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF6B6980)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
