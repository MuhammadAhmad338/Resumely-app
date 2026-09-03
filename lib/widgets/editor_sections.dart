import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/cv_data.dart';
import '../state/cv_controller.dart';

enum EditorSection {
  personal,
  summary,
  experience,
  education,
  skills,
  projects,
  additional,
}

extension EditorSectionInfo on EditorSection {
  String get label => const [
    'Personal',
    'Summary',
    'Experience',
    'Education',
    'Skills',
    'Projects',
    'Additional',
  ][index];
  IconData get icon => const [
    LucideIcons.user,
    LucideIcons.notebookText,
    LucideIcons.briefcaseBusiness,
    LucideIcons.graduationCap,
    LucideIcons.sparkles,
    LucideIcons.folderOpen,
    LucideIcons.circlePlus,
  ][index];
}

class EditorSections extends StatelessWidget {
  const EditorSections({
    super.key,
    required this.controller,
    required this.section,
  });
  final CvController controller;
  final EditorSection section;

  @override
  Widget build(BuildContext context) {
    final data = controller.data;
    return ListView(
      key: PageStorageKey(section),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
      children: [
        _sectionHeader(context),
        const SizedBox(height: 20),
        if (section == EditorSection.personal) ...[
          _field('Full name', data.fullName, (v) => data.fullName = v),
          _field(
            'Professional headline',
            data.headline,
            (v) => data.headline = v,
          ),
          _field(
            'Email',
            data.email,
            (v) => data.email = v,
            type: TextInputType.emailAddress,
          ),
          _field(
            'Phone',
            data.phone,
            (v) => data.phone = v,
            type: TextInputType.phone,
          ),
          _field('Location', data.location, (v) => data.location = v),
          _field(
            'Website / portfolio',
            data.website,
            (v) => data.website = v,
            type: TextInputType.url,
          ),
        ],
        if (section == EditorSection.summary)
          _field(
            'Professional summary',
            data.summary,
            (v) => data.summary = v,
            lines: 8,
            hint:
                'Describe your strengths, experience, and the value you bring.',
          ),
        if (section == EditorSection.experience) ...[
          for (var i = 0; i < data.experience.length; i++)
            KeyedSubtree(
              key: ObjectKey(data.experience[i]),
              child: _experienceCard(context, data.experience[i], i),
            ),
          _addButton(
            'Add experience',
            () => data.experience = [...data.experience, Experience()],
          ),
        ],
        if (section == EditorSection.education) ...[
          for (var i = 0; i < data.education.length; i++)
            KeyedSubtree(
              key: ObjectKey(data.education[i]),
              child: _educationCard(context, data.education[i], i),
            ),
          _addButton(
            'Add education',
            () => data.education = [...data.education, Education()],
          ),
        ],
        if (section == EditorSection.skills)
          _stringList('Skill', data.skills, (value) => data.skills = value),
        if (section == EditorSection.projects) ...[
          for (var i = 0; i < data.projects.length; i++)
            KeyedSubtree(
              key: ObjectKey(data.projects[i]),
              child: _projectCard(context, data.projects[i], i),
            ),
          _addButton(
            'Add project',
            () => data.projects = [...data.projects, Project()],
          ),
        ],
        if (section == EditorSection.additional) ...[
          _subheading('Certifications'),
          _stringList(
            'Certification',
            data.certifications,
            (value) => data.certifications = value,
          ),
          const SizedBox(height: 24),
          _subheading('Languages'),
          _stringList(
            'Language and proficiency',
            data.languages,
            (value) => data.languages = value,
          ),
        ],
      ],
    );
  }

  String get _description => const [
    'Add the contact details employers should use.',
    'Write a focused introduction in two to four sentences.',
    'Show your impact, responsibilities, and progression.',
    'Add degrees, courses, and relevant academic work.',
    'Include skills that match the roles you want.',
    'Highlight work that demonstrates your abilities.',
    'Round out your CV with credentials and languages.',
  ][section.index];

  Widget _sectionHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final progress = (section.index + 1) / EditorSection.values.length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF6F4FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7E4F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: .2),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(section.icon, size: 22, color: Colors.white),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.label,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'STEP ${section.index + 1} OF ${EditorSection.values.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF777487),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _description,
            style: const TextStyle(color: Color(0xFF666477), height: 1.45),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: colors.primary.withValues(alpha: .1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    String value,
    ValueChanged<String> setter, {
    int lines = 1,
    String? hint,
    TextInputType? type,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      initialValue: value,
      maxLines: lines,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: lines > 1,
      ),
      onChanged: (value) {
        setter(value);
        controller.changed();
      },
    ),
  );

  Widget _experienceCard(BuildContext context, Experience item, int index) =>
      _itemCard(
        context,
        'Experience ${index + 1}',
        () =>
            controller.data.experience = [...controller.data.experience]
              ..removeAt(index),
        [
          _field('Role', item.role, (v) => item.role = v),
          _field('Company', item.company, (v) => item.company = v),
          Row(
            children: [
              Expanded(
                child: _field('Start', item.start, (v) => item.start = v),
              ),
              const SizedBox(width: 12),
              Expanded(child: _field('End', item.end, (v) => item.end = v)),
            ],
          ),
          _field(
            'Achievements and responsibilities',
            item.description,
            (v) => item.description = v,
            lines: 5,
          ),
        ],
      );

  Widget _educationCard(BuildContext context, Education item, int index) =>
      _itemCard(
        context,
        'Education ${index + 1}',
        () =>
            controller.data.education = [...controller.data.education]
              ..removeAt(index),
        [
          _field('Degree / qualification', item.degree, (v) => item.degree = v),
          _field('School', item.school, (v) => item.school = v),
          Row(
            children: [
              Expanded(
                child: _field('Start', item.start, (v) => item.start = v),
              ),
              const SizedBox(width: 12),
              Expanded(child: _field('End', item.end, (v) => item.end = v)),
            ],
          ),
          _field('Details', item.details, (v) => item.details = v, lines: 3),
        ],
      );

  Widget _projectCard(BuildContext context, Project item, int index) =>
      _itemCard(
        context,
        'Project ${index + 1}',
        () =>
            controller.data.projects = [...controller.data.projects]
              ..removeAt(index),
        [
          _field('Project name', item.name, (v) => item.name = v),
          _field(
            'Link',
            item.link,
            (v) => item.link = v,
            type: TextInputType.url,
          ),
          _field(
            'Description',
            item.description,
            (v) => item.description = v,
            lines: 4,
          ),
        ],
      );

  Widget _itemCard(
    BuildContext context,
    String title,
    VoidCallback remove,
    List<Widget> children,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE7E5EE)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(13, 7, 7, 7),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F6FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () {
                    remove();
                    controller.changed();
                  },
                  color: const Color(0xFF9A5962),
                  icon: const Icon(LucideIcons.trash2, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );

  Widget _stringList(
    String label,
    List<String> values,
    ValueChanged<List<String>> setter,
  ) => Column(
    children: [
      for (var i = 0; i < values.length; i++)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(label, values[i], (v) {
                final copy = [...values];
                copy[i] = v;
                setter(copy);
              }),
            ),
            IconButton(
              onPressed: () {
                final copy = [...values]..removeAt(i);
                setter(copy);
                controller.changed();
              },
              icon: const Icon(LucideIcons.x),
            ),
          ],
        ),
      _addButton('Add $label', () => setter([...values, ''])),
    ],
  );

  Widget _addButton(String label, VoidCallback add) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () {
        add();
        controller.changed();
      },
      icon: const Icon(LucideIcons.plus),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
  );

  Widget _subheading(String value) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        value,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
