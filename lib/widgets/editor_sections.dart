import 'package:flutter/material.dart';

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
    Icons.person_outline,
    Icons.notes,
    Icons.work_outline,
    Icons.school_outlined,
    Icons.auto_awesome_outlined,
    Icons.folder_outlined,
    Icons.add_circle_outline,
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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                section.icon,
                size: 21,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.label,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Section ${section.index + 1} of ${EditorSection.values.length}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(_description, style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 22),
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
      side: BorderSide(color: Colors.grey.shade200),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: () {
                  remove();
                  controller.changed();
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      _addButton('Add $label', () => setter([...values, ''])),
    ],
  );

  Widget _addButton(String label, VoidCallback add) => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton.icon(
      onPressed: () {
        add();
        controller.changed();
      },
      icon: const Icon(Icons.add),
      label: Text(label),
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
