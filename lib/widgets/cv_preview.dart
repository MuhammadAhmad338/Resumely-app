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
                child: _page(),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _page() {
    final serif = template.serif ? 'serif' : null;
    final normal = TextStyle(
      fontFamily: serif,
      fontSize: 12,
      height: 1.35,
      color: const Color(0xFF25252B),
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
      _section('Contact', [Text(_contact, style: normal)]),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: template.layout == TemplateLayout.modern
                    ? template.accent
                    : null,
                padding: template.layout == TemplateLayout.modern
                    ? const EdgeInsets.all(24)
                    : EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.fullName.isEmpty ? 'YOUR NAME' : data.fullName,
                      style: TextStyle(
                        fontFamily: serif,
                        fontSize: 34,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: template.layout == TemplateLayout.modern
                            ? Colors.white
                            : template.accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.headline,
                      style: TextStyle(
                        fontFamily: serif,
                        fontSize: 16,
                        color: template.layout == TemplateLayout.modern
                            ? Colors.white
                            : Colors.grey.shade700,
                      ),
                    ),
                    if (template.layout != TemplateLayout.sidebar) ...[
                      const SizedBox(height: 10),
                      Text(
                        _contact,
                        style: TextStyle(
                          fontFamily: serif,
                          fontSize: 10,
                          color: template.layout == TemplateLayout.modern
                              ? Colors.white70
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (template.layout == TemplateLayout.sidebar)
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
              else
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [...main, ...sidebar.skip(1)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w800,
            color: template.accent,
          ),
        ),
        Container(
          height: 1.5,
          margin: const EdgeInsets.only(top: 4, bottom: 9),
          color: template.accent,
        ),
        ...children,
      ],
    ),
  );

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
              fontWeight: FontWeight.w600,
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
  String get _contact => [
    data.email,
    data.phone,
    data.location,
    data.website,
  ].where((e) => e.trim().isNotEmpty).join('   •   ');
  static String _dates(String start, String end) =>
      [start, end].where((e) => e.trim().isNotEmpty).join(' — ');
}
