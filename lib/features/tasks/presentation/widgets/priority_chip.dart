import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';

class PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const PriorityChip({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (priority) {
      case TaskPriority.low:
        backgroundColor = Colors.blue.withValues(alpha: 0.15);
        textColor = Colors.blue;
        break;
      case TaskPriority.medium:
        backgroundColor = Colors.orange.withValues(alpha: 0.15);
        textColor = Colors.orange;
        break;
      case TaskPriority.high:
        backgroundColor = Colors.red.withValues(alpha: 0.15);
        textColor = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        priority.displayName,
        style: TextStyle(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
