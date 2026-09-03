import 'package:flutter/material.dart';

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
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose a template',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              '21 layouts and color treatments. Your content stays unchanged.',
            ),
          ],
        ),
      ),
      Expanded(
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
            childAspectRatio: .8,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? item.accent : Colors.grey.shade300,
                    width: selected ? 2.5 : 1,
                  ),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 13,
                              width: 75,
                              color: item.accent,
                            ),
                            const SizedBox(height: 8),
                            Container(height: 4, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Container(height: 5, width: 45, color: item.accent),
                            const SizedBox(height: 5),
                            ...List.generate(
                              5,
                              (_) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Container(
                                  height: 3,
                                  color: Colors.grey.shade200,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                          Icon(
                            Icons.check_circle,
                            size: 18,
                            color: item.accent,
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
}
