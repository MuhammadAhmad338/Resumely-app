import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
      final width = MediaQuery.sizeOf(context).width;
      final wide = width >= 1100;
      final compact = width < 360;
      return Scaffold(
        appBar: AppBar(
          toolbarHeight: 68,
          shape: const Border(bottom: BorderSide(color: Color(0xFFEAE9F1))),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF5B4BE7), Color(0xFF8876F7)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x295B4BE7),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.fileText,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 10),
                const Text('Resumely'),
              ],
              if (width >= 1300) ...[
                const SizedBox(width: 12),
                Icon(
                  widget.controller.saving
                      ? LucideIcons.loaderCircle
                      : LucideIcons.cloudCheck,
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
            if (wide)
              OutlinedButton.icon(
                onPressed: () =>
                    TemplatePicker.show(context, widget.controller),
                icon: const Icon(LucideIcons.layoutTemplate, size: 18),
                label: const Text('Templates'),
              )
            else
              IconButton(
                tooltip: 'Templates',
                onPressed: () =>
                    TemplatePicker.show(context, widget.controller),
                icon: const Icon(LucideIcons.layoutTemplate),
              ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              tooltip: 'Export CV',
              icon: const Icon(LucideIcons.share2),
              onSelected: _export,
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'pdf',
                  child: ListTile(
                    leading: Icon(LucideIcons.fileDown),
                    title: Text('Download / print PDF'),
                  ),
                ),
                PopupMenuItem(
                  value: 'share',
                  child: ListTile(
                    leading: Icon(LucideIcons.share2),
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

  Widget _bottomBar() => NavigationBar(
    selectedIndex: _phoneTab,
    onDestinationSelected: (index) => setState(() => _phoneTab = index),
    destinations: const [
      NavigationDestination(
        icon: Icon(LucideIcons.filePenLine),
        selectedIcon: Icon(LucideIcons.filePenLine),
        label: 'Edit',
      ),
      NavigationDestination(
        icon: Icon(LucideIcons.eye),
        selectedIcon: Icon(LucideIcons.eye),
        label: 'Preview',
      ),
      NavigationDestination(
        icon: Icon(LucideIcons.sparkles),
        selectedIcon: Icon(LucideIcons.sparkles),
        label: 'Coach',
      ),
    ],
  );

  Widget _wideLayout() => Row(
    children: [
      NavigationRail(
        backgroundColor: Colors.white,
        minWidth: 92,
        minExtendedWidth: 180,
        groupAlignment: -.75,
        useIndicator: true,
        indicatorColor: Theme.of(context).colorScheme.primaryContainer,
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

  Widget _phoneLayout() => IndexedStack(
    index: _phoneTab,
    children: [
      Column(
        children: [
          _phoneSectionPicker(),
          Expanded(
            child: EditorSections(
              controller: widget.controller,
              section: _section,
            ),
          ),
        ],
      ),
      _previewPane(),
      CoachPanel(controller: widget.controller),
    ],
  );

  Widget _phoneSectionPicker() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 16),
          itemCount: EditorSection.values.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final section = EditorSection.values[index];
            final selected = section == _section;
            return InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: () => setState(() => _section = section),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  color: selected ? colors.primary : const Color(0xFFF5F4FA),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: selected ? colors.primary : const Color(0xFFE7E5EE),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      section.icon,
                      size: 17,
                      color: selected ? Colors.white : const Color(0xFF666477),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      section.label,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF4E4C5E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _previewPane() => ColoredBox(
    color: const Color(0xFFF0EFF7),
    child: Column(
      children: [
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE4E4EC))),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  LucideIcons.eye,
                  size: 17,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Live preview',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () =>
                        TemplatePicker.show(context, widget.controller),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F5FA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: widget.controller.template.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              widget.controller.template.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
