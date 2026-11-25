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

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          teacher.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${teacher.subject} • $reviewCount review${reviewCount == 1 ? '' : 's'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const SizedBox(width: 4),
            Text(
              reviewCount > 0 ? averageRating.toStringAsFixed(1) : 'N/A',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}