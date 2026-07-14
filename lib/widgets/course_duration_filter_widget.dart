import 'package:flutter/material.dart';
import '../services/filter_service.dart';

class CourseDurationFilterWidget extends StatelessWidget {
  final String examType;
  final CourseDurationFilterService service;
  final List<String> options;
  final VoidCallback onChanged;
  final bool isMobile;

  const CourseDurationFilterWidget({
    super.key,
    required this.examType,
    required this.service,
    required this.options,
    required this.onChanged,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final selection = service.get(examType);

    if (isMobile) {
      return ExpansionTile(
        title: const Text('Course Duration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: options.map((opt) {
          final selected = selection.contains(opt);
          return CheckboxListTile(
            title: Text(opt, style: const TextStyle(fontSize: 12)),
            value: selected,
            dense: true,
            onChanged: (val) {
              if (val == true) {
                selection.add(opt);
              } else {
                selection.remove(opt);
              }
              service.set(examType, selection);
              onChanged();
            },
          );
        }).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Row(
          children: [
            Flexible(
              child: Text('Course Duration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 4),
            Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
          ],
        ),
        const SizedBox(height: 12),
        ...options.map((opt) {
          final selected = selection.contains(opt);
          return Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: selected,
                  onChanged: (val) {
                    if (val == true) {
                      selection.add(opt);
                    } else {
                      selection.remove(opt);
                    }
                    service.set(examType, selection);
                    onChanged();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(opt, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)), overflow: TextOverflow.ellipsis),
              ),
            ],
          );
        }),
      ],
    );
  }
}
