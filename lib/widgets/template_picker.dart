import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/cv_template.dart';
import '../state/cv_controller.dart';

class TemplatePicker extends StatelessWidget {
  const TemplatePicker({super.key, required this.controller});
  final CvController controller;

  static Future<void> show(BuildContext context, CvController controller) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => FractionallySizedBox(
          heightFactor: .82,
          child: TemplatePicker(controller: controller),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 2, 22, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                LucideIcons.layoutTemplate,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose your look',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    '21 professional styles. Your content stays unchanged.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF706E80)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
            childAspectRatio: .76,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: cvTemplates.length,
          itemBuilder: (context, index) {
            final item = cvTemplates[index];
            final selected = controller.template.id == item.id;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                controller.selectTemplate(item);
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
                    color: selected ? item.accent : Colors.grey.shade300,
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
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 5),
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
                            style: const TextStyle(fontWeight: FontWeight.w600),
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
                          ),
                      ],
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

  Widget _miniPreview(CvTemplate item) {
    final modern = item.layout == TemplateLayout.modern;
    final sidebar = item.layout == TemplateLayout.sidebar;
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
