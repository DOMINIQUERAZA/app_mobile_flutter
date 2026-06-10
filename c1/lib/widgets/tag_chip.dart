import 'package:flutter/material.dart';

class TagChip extends StatelessWidget {
  final String tag;
  final VoidCallback onDelete;

  const TagChip({
    Key? key,
    required this.tag,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(tag),
      backgroundColor: Colors.blue.withOpacity(0.2),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDelete,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}