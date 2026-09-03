import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/cv_data.dart';
import '../models/cv_template.dart';

class PdfService {
  static Future<Uint8List> build(CvData data, CvTemplate template) async {
    final fontData = await rootBundle.load('assets/fonts/PlusJakartaSans.ttf');
    final font = pw.Font.ttf(fontData);
    final document = pw.Document(
      title: '${data.fullName} CV',
      author: data.fullName,
    );
    final accent = PdfColor.fromInt(template.accent.toARGB32());
    final heading = pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
      color: accent,
      letterSpacing: 1.2,
    );
    final body = const pw.TextStyle(fontSize: 9, lineSpacing: 2);

    pw.Widget section(String title, List<pw.Widget> children) {
      if (children.isEmpty) return pw.SizedBox();
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title.toUpperCase(), style: heading),
            pw.Container(
              height: 1,
              color: accent,
              margin: const pw.EdgeInsets.only(top: 3, bottom: 7),
            ),
            ...children,
          ],
        ),
      );
    }

    pw.Widget entry(
      String title,
      String subtitle,
      String dates,
      String description,
    ) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 9),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Text(
                dates,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          if (subtitle.isNotEmpty)
            pw.Text(subtitle, style: pw.TextStyle(fontSize: 9, color: accent)),
          if (description.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 3),
              child: pw.Text(description, style: body),
            ),
        ],
      ),
    );

    final mainSections = <pw.Widget>[
      if (data.summary.trim().isNotEmpty)
        section('Profile', [pw.Text(data.summary, style: body)]),
      section(
        'Experience',
        data.experience
            .map(
              (e) => entry(
                e.role,
                e.company,
                _dates(e.start, e.end),
                e.description,
              ),
            )
            .toList(),
      ),
      section(
        'Education',
        data.education
            .map(
              (e) =>
                  entry(e.degree, e.school, _dates(e.start, e.end), e.details),
            )
            .toList(),
      ),
      section(
        'Projects',
        data.projects
            .map((p) => entry(p.name, p.link, '', p.description))
            .toList(),
      ),
    ];

    final sideSections = <pw.Widget>[
      section('Contact', [pw.Text(_contact(data), style: body)]),
      section('Skills', [pw.Text(data.skills.join('  •  '), style: body)]),
      section(
        'Certifications',
        data.certifications.map((e) => pw.Text('• $e', style: body)).toList(),
      ),
      section(
        'Languages',
        data.languages.map((e) => pw.Text('• $e', style: body)).toList(),
      ),
    ];

    document.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: font, bold: font),
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(34),
        build: (_) => [
          pw.Container(
            color: template.layout == TemplateLayout.modern ? accent : null,
            padding: template.layout == TemplateLayout.modern
                ? const pw.EdgeInsets.all(18)
                : pw.EdgeInsets.zero,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  data.fullName.isEmpty ? 'Your Name' : data.fullName,
                  style: pw.TextStyle(
                    fontSize: 27,
                    fontWeight: pw.FontWeight.bold,
                    color: template.layout == TemplateLayout.modern
                        ? PdfColors.white
                        : accent,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  data.headline,
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: template.layout == TemplateLayout.modern
                        ? PdfColors.white
                        : PdfColors.grey700,
                  ),
                ),
                if (template.layout != TemplateLayout.sidebar)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 7),
                    child: pw.Text(
                      _contact(data),
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ),
              ],
            ),
          ),
          if (template.layout == TemplateLayout.sidebar)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 145,
                  padding: const pw.EdgeInsets.only(right: 16),
                  child: pw.Column(children: sideSections),
                ),
                pw.Expanded(child: pw.Column(children: mainSections)),
              ],
            )
          else ...[
            ...mainSections,
            ...sideSections.skip(1),
          ],
        ],
      ),
    );
    return document.save();
  }

  static Future<void> printOrDownload(CvData data, CvTemplate template) async {
    await Printing.layoutPdf(
      onLayout: (_) => build(data, template),
      name: _fileName(data),
    );
  }

  static Future<void> share(CvData data, CvTemplate template) async {
    await Printing.sharePdf(
      bytes: await build(data, template),
      filename: _fileName(data),
    );
  }

  static String _fileName(CvData data) {
    final safe = data.fullName
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return '${safe.isEmpty ? 'my' : safe.toLowerCase()}-cv.pdf';
  }

  static String _contact(CvData data) => [
    data.email,
    data.phone,
    data.location,
    data.website,
  ].where((e) => e.trim().isNotEmpty).join('  •  ');
  static String _dates(String start, String end) =>
      [start, end].where((e) => e.trim().isNotEmpty).join(' — ');
}
