import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/application.dart';

class AnimatedStatusChip extends StatelessWidget {
  final ApplicationStatus status;
  final bool animate;

  const AnimatedStatusChip({
    super.key,
    required this.status,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (status) {
      case ApplicationStatus.applied:
        statusColor = Colors.blue;
        break;
      case ApplicationStatus.shortlisted:
        statusColor = Colors.purple;
        break;
      case ApplicationStatus.interviewScheduled:
        statusColor = Colors.orange;
        break;
      case ApplicationStatus.rejected:
        statusColor = Colors.red;
        break;
      case ApplicationStatus.selected:
        statusColor = Colors.green;
        break;
    }

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: statusColor.withValues(alpha: 0.5), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.displayName,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );

    if (animate) {
      return chip.animate().fadeIn(duration: 400.ms).scale(curve: Curves.easeOutBack);
    }
    return chip;
  }
}
