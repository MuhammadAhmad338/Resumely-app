import 'package:flutter/material.dart';

import '../models/cv_data.dart';
import '../models/cv_template.dart';

class CvPreview extends StatelessWidget {
  const CvPreview({super.key, required this.data, required this.template});
  final CvData data;
  final CvTemplate template;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const pageWidth = 700.0;
      const pageHeight = 990.0;
      final availableWidth = (constraints.maxWidth - 40).clamp(1.0, pageWidth);
      final scale = (availableWidth / pageWidth).clamp(0.1, 1.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: SizedBox(
            width: pageWidth * scale,
            height: pageHeight * scale,
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: pageWidth,
                height: pageHeight,
                child: DefaultTextStyle.merge(
                  style: TextStyle(fontFamily: template.fontFamily),
                  child: _page(),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _page() {
    final cvFont = template.fontFamily;
    final normal = TextStyle(
      fontFamily: cvFont,
      fontSize: 12,
      height: 1.35,
      color: Color(0xFF25252B),
    );

    final main = <Widget>[
      if (data.summary.trim().isNotEmpty)
        _section('Profile', [Text(data.summary, style: normal)]),
      if (data.experience.isNotEmpty)
        _section(
          'Experience',
          data.experience
              .map(
                (e) => _entry(
                  e.role,
                  e.company,
                  _dates(e.start, e.end),
                  e.description,
                ),
              )
              .toList(),
        ),
      if (data.education.isNotEmpty)
        _section(
          'Education',
          data.education
              .map(
                (e) => _entry(
                  e.degree,
                  e.school,
                  _dates(e.start, e.end),
                  e.details,
                ),
              )
              .toList(),
        ),
      if (data.projects.isNotEmpty)
        _section(
          'Projects',
          data.projects
              .map((p) => _entry(p.name, p.link, '', p.description))
              .toList(),
        ),
    ];

    final sidebar = <Widget>[
      _section(
        'Contact',
        _contactItems
            .map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(e, style: normal),
              ),
            )
            .toList(),
      ),
      if (data.skills.isNotEmpty)
        _section('Skills', data.skills.map((e) => _bullet(e)).toList()),
      if (data.certifications.isNotEmpty)
        _section(
          'Certifications',
          data.certifications.map((e) => _bullet(e)).toList(),
        ),
      if (data.languages.isNotEmpty)
        _section('Languages', data.languages.map((e) => _bullet(e)).toList()),
    ];

    final isModern = template.layout == TemplateLayout.modern;
    final isSidebar = template.layout == TemplateLayout.sidebar;
    final isMinimal = template.layout == TemplateLayout.minimal;
    final isExecutive = template.layout == TemplateLayout.executive;
    final isCreative = template.layout == TemplateLayout.creative;

    return Material(
      color: Colors.white,
      elevation: 10,
      borderRadius: BorderRadius.circular(3),
      clipBehavior: Clip.antiAlias,
      shadowColor: Colors.black26,
      child: DefaultTextStyle(
        style: normal,
        child: Padding(
          padding: const EdgeInsets.all(44),
          child: Column(
            crossAxisAlignment: isExecutive
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                color: isModern
                    ? template.accent
                    : isCreative
                    ? template.accent.withValues(alpha: 0.08)
                    : null,
                padding: isModern || isCreative
                    ? const EdgeInsets.all(22)
                    : EdgeInsets.zero,
                decoration: isExecutive
                    ? BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: template.accent, width: 2),
                          top: BorderSide(color: template.accent, width: 4),
                        ),
                      )
                    : null,
                child: Column(
                  crossAxisAlignment: isExecutive
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (isExecutive) const SizedBox(height: 10),
                    Text(
                      data.fullName.isEmpty ? 'YOUR NAME' : data.fullName,
                      style: TextStyle(
                        fontFamily: cvFont,
                        fontSize: isExecutive ? 30 : 34,
                        letterSpacing: isExecutive ? 3.0 : -0.5,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: isModern
                            ? Colors.white
                            : isMinimal
                            ? const Color(0xFF111827)
                            : template.accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.headline,
                      style: TextStyle(
                        fontFamily: cvFont,
                        fontSize: isExecutive ? 14 : 16,
                        letterSpacing: isExecutive ? 1.5 : 0,
                        fontWeight: isExecutive
                            ? FontWeight.w500
                            : FontWeight.normal,
                        color: isModern
                            ? Colors.white
                            : isMinimal
                            ? Colors.grey.shade600
                            : Colors.grey.shade700,
                      ),
                    ),
                    if (!isSidebar) ...[
                      const SizedBox(height: 10),
                      Text(
                        _contact,
                        textAlign: isExecutive
                            ? TextAlign.center
                            : TextAlign.start,
                        style: TextStyle(
                          fontFamily: cvFont,
                          fontSize: 10,
                          color: isModern
                              ? Colors.white70
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                    if (isExecutive) const SizedBox(height: 10),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Content layout
              if (isSidebar)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 190,
                        color: template.accent.withValues(alpha: .07),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: sidebar,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: main,
                        ),
                      ),
                    ],
                  ),
                )
              else if (isCreative)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: main,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Container(
                        width: 170,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBFBFE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: template.accent.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: sidebar,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Column(
                    crossAxisAlignment: isExecutive
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [...main, ...sidebar.skip(1)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    final isMinimal = template.layout == TemplateLayout.minimal;
    final isExecutive = template.layout == TemplateLayout.executive;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: isExecutive
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              letterSpacing: isExecutive ? 2.5 : 1.5,
              fontWeight: FontWeight.bold,
              color: isMinimal ? const Color(0xFF111827) : template.accent,
            ),
          ),
          Container(
            height: isMinimal ? 0.75 : 1.5,
            width: isExecutive ? 120 : double.infinity,
            margin: const EdgeInsets.only(top: 4, bottom: 9),
            color: isMinimal ? Colors.grey.shade400 : template.accent,
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _entry(
    String title,
    String subtitle,
    String dates,
    String description,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              dates,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: template.accent,
            ),
          ),
        if (description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(description),
          ),
      ],
    ),
  );

  Widget _bullet(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text('•  $value'),
  );

  List<String> get _contactItems => [
    data.email,
    data.phone,
    data.location,
    data.website,
  ].where((e) => e.trim().isNotEmpty).toList();

  String get _contact => _contactItems.join('   •   ');

  static String _dates(String start, String end) =>
      [start, end].where((e) => e.trim().isNotEmpty).join(' — ');
}
