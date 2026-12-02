import 'package:flutter/material.dart';
import '../models/teacher.dart';

class TeacherCard extends StatelessWidget {
  final Teacher teacher;
  final double averageRating;
  final int reviewCount;
  final VoidCallback onTap;

  const TeacherCard({
    super.key,
    required this.teacher,
    required this.averageRating,
    required this.reviewCount,
    required this.onTap,
  });

  String _getInitials(String fullName) {
    final titles = {'mr.', 'ms.', 'mrs.', 'dr.', 'prof.'};
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => !titles.contains(p.toLowerCase()))
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Text(
            _getInitials(teacher.name),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          teacher.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${teacher.subject} • $reviewCount review${reviewCount == 1 ? '' : 's'}',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: reviewCount > 0
                ? Colors.amber.withValues(alpha: 0.15)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star,
                color: reviewCount > 0 ? Colors.amber.shade700 : Colors.grey,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                reviewCount > 0 ? averageRating.toStringAsFixed(1) : 'N/A',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}