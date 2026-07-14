import 'package:flutter/material.dart';
import '../services/filter_service.dart';

class BranchFilterWidget extends StatefulWidget {
  final String examType;
  final BranchFilterService service;
  final List<String> options;
  final VoidCallback onChanged;
  final bool isMobile;

  const BranchFilterWidget({
    super.key,
    required this.examType,
    required this.service,
    required this.options,
    required this.onChanged,
    this.isMobile = false,
  });

  @override
  State<BranchFilterWidget> createState() => _BranchFilterWidgetState();
}

class _BranchFilterWidgetState extends State<BranchFilterWidget> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final selection = widget.service.get(widget.examType);
    final filteredOptions = widget.options
        .where((opt) => opt.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (widget.isMobile) {
      return ExpansionTile(
        title: const Text('Branch Types', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search branches...',
                prefixIcon: const Icon(Icons.search, size: 14),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
          ),
          ...filteredOptions.map((opt) {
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
                widget.service.set(widget.examType, selection);
                widget.onChanged();
              },
            );
          }),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Row(
          children: [
            Flexible(
              child: Text('Branch Types', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 4),
            Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 32,
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 14, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: SingleChildScrollView(
            child: Column(
              children: filteredOptions.map((opt) {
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
                          widget.service.set(widget.examType, selection);
                          widget.onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        opt,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
