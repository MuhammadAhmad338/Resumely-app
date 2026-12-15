import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/cv_data.dart';
import '../state/cv_controller.dart';
import 'resume_import.dart';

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
        const SizedBox(height: 24),
        if (section == EditorSection.personal) ...[
          ImportCvCard(controller: controller),
          _field(
            'Full name',
            data.fullName,
            (v) => data.fullName = v,
            icon: LucideIcons.user,
          ),
          _field(
            'Professional headline',
            data.headline,
            (v) => data.headline = v,
            icon: LucideIcons.badgeCheck,
          ),
          _subheading('Contact'),
          _field(
            'Email',
            data.email,
            (v) => data.email = v,
            type: TextInputType.emailAddress,
            icon: LucideIcons.mail,
          ),
          _field(
            'Phone',
            data.phone,
            (v) => data.phone = v,
            type: TextInputType.phone,
            icon: LucideIcons.phone,
          ),
          _field(
            'Location',
            data.location,
            (v) => data.location = v,
            icon: LucideIcons.mapPin,
          ),
          _field(
            'Website / portfolio',
            data.website,
            (v) => data.website = v,
            type: TextInputType.url,
            icon: LucideIcons.globe,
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
    final total = EditorSection.values.length;
    final step = section.index + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF5B4BE7), Color(0xFF8B72FF)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: .22),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(section.icon, size: 22, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step $step of $total',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    section.label,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _description,
          style: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF6B6980),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < step
                        ? colors.primary
                        : colors.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _field(
    String label,
    String value,
    ValueChanged<String> setter, {
    int lines = 1,
    String? hint,
    TextInputType? type,
    IconData? icon,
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
        prefixIcon: icon == null ? null : Icon(icon, size: 19),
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
  ) {
    final colors = Theme.of(context).colorScheme;
    final number = title.split(' ').last;
    final label = title.substring(0, title.lastIndexOf(' '));
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    number,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () {
                    remove();
                    controller.changed();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFF1F2),
                    foregroundColor: const Color(0xFFE11D48),
                  ),
                  icon: const Icon(LucideIcons.trash2, size: 17),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            ...children,
          ],
        ),
      ),
    );
  }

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
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 6),
              child: IconButton(
                tooltip: 'Remove',
                onPressed: () {
                  final copy = [...values]..removeAt(i);
                  setter(copy);
                  controller.changed();
                },
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F0F6),
                  foregroundColor: const Color(0xFF6B6980),
                ),
                icon: const Icon(LucideIcons.x, size: 18),
              ),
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
      icon: const Icon(LucideIcons.plus, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFF3F1FF),
        foregroundColor: const Color(0xFF5B4BE7),
        side: const BorderSide(color: Color(0xFFDCD6FF)),
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
    ),
  );

  Widget _subheading(String value) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 12),
      child: Text(
        value.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: Color(0xFF8A889C),
        ),
      ),
    ),
  );
}
