import 'package:flutter/material.dart';
import '../services/filter_service.dart';

class PackageFilterWidget extends StatelessWidget {
  final String examType;
  final PackageFilterService service;
  final VoidCallback onChanged;

  const PackageFilterWidget({
    super.key,
    required this.examType,
    required this.service,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final values = service.get(examType);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text('Average Package (Min LPA)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${values.start.round()} LPA – ${values.end.round()} LPA',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB), fontSize: 13),
            ),
          ],
        ),
        RangeSlider(
          values: values,
          min: 0,
          max: 50,
          divisions: 50,
          labels: RangeLabels(
            '${values.start.round()} LPA',
            '${values.end.round()} LPA',
          ),
          onChanged: (v) {
            service.set(examType, v);
            onChanged();
          },
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0 LPA', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            Text('50 LPA+', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        )
      ],
    );
  }
}
