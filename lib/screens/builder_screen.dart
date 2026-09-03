import 'package:flutter/material.dart';

import '../services/pdf_service.dart';
import '../state/cv_controller.dart';
import '../widgets/coach_panel.dart';
import '../widgets/cv_preview.dart';
import '../widgets/editor_sections.dart';
import '../widgets/template_picker.dart';

class BuilderScreen extends StatefulWidget {
  const BuilderScreen({super.key, required this.controller});
  final CvController controller;

  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  EditorSection _section = EditorSection.personal;
  int _phoneTab = 0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final wide = MediaQuery.sizeOf(context).width >= 1100;
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 8),
              const Text('CV Builder'),
              if (wide) ...[
                const SizedBox(width: 12),
                Icon(
                  widget.controller.saving
                      ? Icons.sync
                      : Icons.cloud_done_outlined,
                  size: 15,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 5),
                Text(
                  widget.controller.saving ? 'Saving…' : 'Saved locally',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Templates',
              onPressed: () => TemplatePicker.show(context, widget.controller),
              icon: const Icon(Icons.dashboard_customize_outlined),
            ),
            PopupMenuButton<String>(
              tooltip: 'Export CV',
              icon: const Icon(Icons.ios_share),
              onSelected: _export,
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'pdf',
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined),
                    title: Text('Download / print PDF'),
                  ),
                ),
                PopupMenuItem(
                  value: 'share',
                  child: ListTile(
                    leading: Icon(Icons.share_outlined),
                    title: Text('Share PDF'),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: wide ? _wideLayout() : _phoneLayout(),
        bottomNavigationBar: wide ? null : _bottomBar(),
      );
    },
  );

  Widget _bottomBar() {
    const items = [
      (Icons.edit_note_outlined, Icons.edit_note_rounded, 'Edit'),
      (Icons.visibility_outlined, Icons.visibility_rounded, 'Preview'),
      (Icons.auto_awesome_outlined, Icons.auto_awesome_rounded, 'Coach'),
    ];
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white,
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Container(
          height: 72,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFE7E7EF))),
          ),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: Semantics(
                    selected: _phoneTab == index,
                    button: true,
                    label: items[index].$3,
                    child: InkWell(
                      onTap: () => setState(() => _phoneTab = index),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            width: 62,
                            height: 32,
                            decoration: BoxDecoration(
                              color: _phoneTab == index
                                  ? colors.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              child: Icon(
                                _phoneTab == index
                                    ? items[index].$2
                                    : items[index].$1,
                                key: ValueKey(_phoneTab == index),
                                size: 22,
                                color: _phoneTab == index
                                    ? colors.primary
                                    : const Color(0xFF59596B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[index].$3,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1,
                              fontWeight: _phoneTab == index
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: _phoneTab == index
                                  ? colors.primary
                                  : const Color(0xFF59596B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wideLayout() => Row(
    children: [
      NavigationRail(
        backgroundColor: Colors.white,
        selectedIndex: _section.index,
        onDestinationSelected: (value) =>
            setState(() => _section = EditorSection.values[value]),
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final section in EditorSection.values)
            NavigationRailDestination(
              icon: Icon(section.icon),
              label: Text(section.label),
            ),
        ],
      ),
      const VerticalDivider(width: 1),
      Expanded(
        flex: 5,
        child: EditorSections(controller: widget.controller, section: _section),
      ),
      const VerticalDivider(width: 1),
      Expanded(flex: 6, child: _previewPane()),
      SizedBox(width: 330, child: CoachPanel(controller: widget.controller)),
    ],
  );

  Widget _phoneLayout() {
    if (_phoneTab == 1) {
      return _previewPane();
    }
    if (_phoneTab == 2) return CoachPanel(controller: widget.controller);
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: DropdownButtonFormField<EditorSection>(
            initialValue: _section,
            decoration: const InputDecoration(
              labelText: 'CV section',
              isDense: true,
            ),
            items: [
              for (final section in EditorSection.values)
                DropdownMenuItem(
                  value: section,
                  child: Row(
                    children: [
                      Icon(section.icon, size: 18),
                      const SizedBox(width: 10),
                      Text(section.label),
                    ],
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _section = value);
              }
            },
          ),
        ),
        Expanded(
          child: EditorSections(
            controller: widget.controller,
            section: _section,
          ),
        ),
      ],
    );
  }

  Widget _previewPane() => ColoredBox(
    color: const Color(0xFFEDEDF4),
    child: Column(
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE4E4EC))),
          ),
          child: Row(
            children: [
              const Icon(Icons.visibility_outlined, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Live preview',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  widget.controller.template.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: CvPreview(
            data: widget.controller.data,
            template: widget.controller.template,
          ),
        ),
      ],
    ),
  );

  Future<void> _export(String action) async {
    try {
      if (action == 'share') {
        await PdfService.share(
          widget.controller.data,
          widget.controller.template,
        );
      } else {
        await PdfService.printOrDownload(
          widget.controller.data,
          widget.controller.template,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not export PDF: $error')));
      }
    }
  }
}
