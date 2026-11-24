import 'package:flutter/material.dart';
import '../services/pdf_service.dart';
import '../services/premium_service.dart';
import '../state/cv_controller.dart';
import '../widgets/coach_panel.dart';
import '../widgets/cv_preview.dart';
import '../widgets/editor_sections.dart';
import '../widgets/template_picker.dart';
import '../widgets/premium_modal.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BuilderScreen extends StatefulWidget {
  const BuilderScreen({super.key, required this.controller});
  final CvController controller;

  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  EditorSection _section = EditorSection.personal;
  int _phoneTab = 0;

  static const _ink = Color(0xFF16152A);
  static const _muted = Color(0xFF6B6980);
  static const _line = Color(0xFFE6E5EF);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final width = MediaQuery.sizeOf(context).width;
      final wide = width >= 1100;

      return Scaffold(
        appBar: _appBar(width),
        body: wide ? _wideLayout() : _phoneLayout(),
        bottomNavigationBar: wide ? null : _bottomBar(),
      );
    },
  );

  PreferredSizeWidget _appBar(double width) {
    final compact = width < 360;
    final wide = width >= 1100;
    final isPremium = widget.controller.isPremium;
    final remaining = widget.controller.remainingDownloads;
    final saving = widget.controller.saving;

    return AppBar(
      toolbarHeight: 68,
      titleSpacing: 16,
      shape: const Border(bottom: BorderSide(color: _line)),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5B4BE7), Color(0xFF8B72FF)],
              ),
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x335B4BE7),
                  blurRadius: 14,
                  offset: Offset(0, 5),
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
            const SizedBox(width: 11),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Resumely'),
                    if (isPremium) ...[
                      const SizedBox(width: 7),
                      const _ProBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 1),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Row(
                    key: ValueKey(saving),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        saving
                            ? LucideIcons.loaderCircle
                            : LucideIcons.cloudCheck,
                        size: 12,
                        color: saving ? _muted : const Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        saving ? 'Saving…' : 'All changes saved',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else if (isPremium) ...[
            const SizedBox(width: 8),
            const _ProBadge(),
          ],
        ],
      ),
      actions: [
        if (!isPremium)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Material(
              color: const Color(0xFFFFF4D6),
              shape: const StadiumBorder(
                side: BorderSide(color: Color(0xFFFCE3A1)),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => PremiumModal.show(
                  context,
                  widget.controller,
                  reason: remaining == 0
                      ? PremiumModalReason.downloadLimit
                      : PremiumModalReason.general,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.crown,
                        size: 14,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        remaining > 0 ? '$remaining left' : 'Upgrade',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (wide)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: OutlinedButton.icon(
              onPressed: () => TemplatePicker.show(context, widget.controller),
              icon: const Icon(LucideIcons.layoutTemplate, size: 18),
              label: const Text('Templates'),
            ),
          )
        else
          IconButton(
            tooltip: 'Templates',
            onPressed: () => TemplatePicker.show(context, widget.controller),
            icon: const Icon(LucideIcons.layoutTemplate, size: 21),
          ),
        const SizedBox(width: 2),
        PopupMenuButton<String>(
          tooltip: 'Export CV',
          offset: const Offset(0, 52),
          onSelected: _export,
          itemBuilder: (_) => [
            _exportItem(
              'pdf',
              LucideIcons.fileDown,
              'Download PDF',
              'Save or print your CV',
            ),
            _exportItem(
              'share',
              LucideIcons.share2,
              'Share PDF',
              'Send it via any app',
            ),
          ],
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 11),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.download, size: 18, color: Colors.white),
                if (!compact) ...[
                  const SizedBox(width: 7),
                  const Text(
                    'Export',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
      ],
    );
  }

  PopupMenuItem<String> _exportItem(
    String value,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final isPremium = widget.controller.isPremium;
    final remaining = widget.controller.remainingDownloads;
    final colors = Theme.of(context).colorScheme;
    return PopupMenuItem(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: colors.primary),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: isPremium
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: remaining > 0
                      ? colors.primaryContainer
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  remaining > 0 ? '$remaining free' : 'Limit',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: remaining > 0
                        ? colors.primary
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _bottomBar() => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: _line)),
    ),
    child: NavigationBar(
      selectedIndex: _phoneTab,
      onDestinationSelected: (index) => setState(() => _phoneTab = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(LucideIcons.filePenLine),
          label: 'Edit',
        ),
        NavigationDestination(icon: Icon(LucideIcons.eye), label: 'Preview'),
        NavigationDestination(icon: Icon(LucideIcons.sparkles), label: 'Coach'),
      ],
    ),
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
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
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
      const VerticalDivider(width: 1),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .015),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: EditorSections(
                key: ValueKey(_section),
                controller: widget.controller,
                section: _section,
              ),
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
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _line)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: EditorSection.values.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final section = EditorSection.values[index];
            final selected = section == _section;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _section = section),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: ShapeDecoration(
                    color: selected ? _ink : Colors.white,
                    shape: StadiumBorder(
                      side: BorderSide(color: selected ? _ink : _line),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        section.icon,
                        size: 16,
                        color: selected ? Colors.white : colors.primary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        section.label,
                        style: TextStyle(
                          color: selected ? Colors.white : _ink,
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _previewPane() {
    final controller = widget.controller;
    final colors = Theme.of(context).colorScheme;
    final limitReached = controller.hasReachedDownloadLimit;
    final limit = PremiumService.freeDownloadLimit;
    final used = (limit - controller.remainingDownloads).clamp(0, limit);

    return ColoredBox(
      color: const Color(0xFFEFEEF6),
      child: Column(
        children: [
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _line)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Live preview',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Material(
                      color: const Color(0xFFF4F3F9),
                      shape: const StadiumBorder(),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => TemplatePicker.show(context, controller),
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 200),
                          padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: controller.template.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  controller.template.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (controller.template.isPremium) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  LucideIcons.crown,
                                  size: 12,
                                  color: Color(0xFFD97706),
                                ),
                              ],
                              const SizedBox(width: 3),
                              const Icon(
                                LucideIcons.chevronDown,
                                size: 14,
                                color: _muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!controller.isPremium)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
              decoration: BoxDecoration(
                color: limitReached ? const Color(0xFFFFF1F1) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: limitReached ? const Color(0xFFFECACA) : _line,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    limitReached ? LucideIcons.circleAlert : LucideIcons.gift,
                    size: 18,
                    color: limitReached
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          limitReached
                              ? 'Free download limit reached'
                              : '${controller.remainingDownloads} of $limit free downloads left',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: limitReached
                                ? const Color(0xFFB91C1C)
                                : _ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: used / limit,
                            minHeight: 4,
                            color: limitReached
                                ? const Color(0xFFDC2626)
                                : const Color(0xFFF59E0B),
                            backgroundColor: const Color(0xFFF1F0F6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => PremiumModal.show(
                      context,
                      controller,
                      reason: limitReached
                          ? PremiumModalReason.downloadLimit
                          : PremiumModalReason.general,
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      backgroundColor: limitReached
                          ? const Color(0xFFDC2626)
                          : colors.primary,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Upgrade'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: CvPreview(
              data: controller.data,
              template: controller.template,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(String action) async {
    final controller = widget.controller;

    // Check if current template is premium and user is not
    if (controller.template.isPremium && !controller.isPremium) {
      final upgraded = await PremiumModal.show(
        context,
        controller,
        reason: PremiumModalReason.premiumTemplate,
      );
      if (upgraded != true) return;
    }

    if (!mounted) return;

    // Check if free user reached the 3 download limit
    if (controller.hasReachedDownloadLimit) {
      final upgraded = await PremiumModal.show(
        context,
        controller,
        reason: PremiumModalReason.downloadLimit,
      );
      if (upgraded != true) return;
    }

    try {
      if (action == 'share') {
        await PdfService.share(controller.data, controller.template);
      } else {
        await PdfService.printOrDownload(controller.data, controller.template);
      }

      // Record successful export
      await controller.recordExport();

      if (mounted && !controller.isPremium) {
        final left = controller.remainingDownloads;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              left > 0
                  ? 'PDF exported! You have $left free export${left == 1 ? '' : 's'} remaining.'
                  : 'PDF exported! You have used all 3 free exports.',
            ),
          ),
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

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.crown, color: Colors.white, size: 10),
        SizedBox(width: 3),
        Text(
          'PRO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: .4,
          ),
        ),
      ],
    ),
  );
}
