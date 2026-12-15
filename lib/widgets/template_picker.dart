import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/cv_template.dart';
import '../state/cv_controller.dart';
import '../services/premium_service.dart';
import '../services/telemetry.dart';
import 'premium_modal.dart';

class TemplatePicker extends StatefulWidget {
  const TemplatePicker({super.key, required this.controller});
  final CvController controller;

  static Future<void> show(BuildContext context, CvController controller) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => FractionallySizedBox(
          heightFactor: .86,
          child: TemplatePicker(controller: controller),
        ),
      );

  @override
  State<TemplatePicker> createState() => _TemplatePickerState();
}

class _TemplatePickerState extends State<TemplatePicker> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    final filteredTemplates = cvTemplates.where((t) {
      if (_filter == 'Free') return !t.isPremium;
      if (_filter == 'Premium') return t.isPremium;
      if (_filter == 'Classic') return t.layout == TemplateLayout.classic;
      if (_filter == 'Modern') return t.layout == TemplateLayout.modern;
      if (_filter == 'Sidebar') return t.layout == TemplateLayout.sidebar;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 2, 22, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  LucideIcons.layoutTemplate,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Choose your look',
                          style: theme.textTheme.headlineSmall,
                        ),
                        if (PremiumService.enabled && controller.isPremium) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB703),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'PRO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E1B39),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${cvTemplates.length} curated styles including executive & modern designs.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF706E80),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Filter chips bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final cat in [
                'All',
                if (PremiumService.enabled) ...['Free', 'Premium'],
                'Classic',
                'Modern',
                'Sidebar',
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (cat == 'Premium') ...[
                          const Icon(
                            LucideIcons.crown,
                            size: 13,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(cat),
                      ],
                    ),
                    selected: _filter == cat,
                    onSelected: (selected) {
                      if (selected) setState(() => _filter = cat);
                    },
                    selectedColor: theme.colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: _filter == cat
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: _filter == cat
                          ? theme.colorScheme.primary
                          : const Color(0xFF555464),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
              childAspectRatio: .74,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: filteredTemplates.length,
            itemBuilder: (context, index) {
              final item = filteredTemplates[index];
              final selected = controller.template.id == item.id;
              final locked = item.isPremium && !controller.isPremium;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  if (locked) {
                    PremiumModal.show(
                      context,
                      controller,
                      reason: PremiumModalReason.premiumTemplate,
                    );
                    return;
                  }
                  controller.selectTemplate(item);
                  Telemetry.log('select_template', {
                    'template': item.id,
                    'layout': item.layout.name,
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: selected
                        ? item.accent.withValues(alpha: .055)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? item.accent
                          : locked
                          ? const Color(0xFFFDE68A)
                          : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D17172B),
                        blurRadius: 14,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(10),
                              child: _miniPreview(item),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              if (selected)
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: item.accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    LucideIcons.check,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                )
                              else if (locked)
                                const Icon(
                                  LucideIcons.lock,
                                  size: 15,
                                  color: Color(0xFFD97706),
                                ),
                            ],
                          ),
                        ],
                      ),
                      // Premium badge tag
                      if (PremiumService.enabled && item.isPremium)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.crown,
                                  color: Colors.white,
                                  size: 10,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  item.tag ?? 'PRO',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _miniPreview(CvTemplate item) {
    final modern = item.layout == TemplateLayout.modern;
    final sidebar = item.layout == TemplateLayout.sidebar;
    final minimal = item.layout == TemplateLayout.minimal;
    final executive = item.layout == TemplateLayout.executive;
    final creative = item.layout == TemplateLayout.creative;

    if (minimal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 5, width: 60, color: item.accent),
          const SizedBox(height: 4),
          Container(height: 2, width: 40, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                7,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    height: 2.5,
                    width: i.isEven ? 80 : 60,
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (executive) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(height: 5, width: 55, color: item.accent),
          const SizedBox(height: 3),
          Container(height: 1.5, width: 35, color: Colors.grey.shade400),
          const SizedBox(height: 4),
          Container(height: 1, width: double.infinity, color: item.accent),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              children: List.generate(
                6,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    height: 2.5,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (creative) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: item.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 4, color: item.accent),
                    const SizedBox(height: 3),
                    Container(height: 2, color: Colors.grey.shade300),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: List.generate(
                      5,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Container(
                          height: 3,
                          color: Colors.grey.shade200,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 25,
                  decoration: BoxDecoration(
                    color: item.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: modern ? 38 : 14,
          width: modern ? double.infinity : 76,
          color: item.accent,
        ),
        const SizedBox(height: 8),
        Container(height: 4, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sidebar) ...[
                Container(width: 30, color: item.accent.withValues(alpha: .14)),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 5, width: 45, color: item.accent),
                    const SizedBox(height: 6),
                    ...List.generate(
                      6,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Container(
                          height: 3,
                          color: Colors.grey.shade200,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
