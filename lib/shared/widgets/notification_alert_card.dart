import 'package:flock_pilot/shared/utils/type_colors.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum TimeAlignment { top, bottom }

class NotificationAlertCard extends StatelessWidget {
  const NotificationAlertCard({
    required this.title,
    this.message,
    this.amount,
    this.isNotification = true,
    this.timeAlign = TimeAlignment.bottom,
    this.time,
    required this.type,
    required this.icon,
    super.key,
  });

  final String title;
  final String? message;
  final String? time;
  final String type;
  final FaIconData icon;
  final bool isNotification;
  final String? amount;
  final TimeAlignment timeAlign;

  @override
  Widget build(BuildContext context) {
    final accentColor = statusColor(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 5),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: accentColor.withValues(alpha: 0.15)),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =========================
          // Icon
          // =========================
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),

            child: FaIcon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 18,
            ),
          ),

          const SizedBox(width: 14),

          // =========================
          // Content
          // =========================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),

                    if (isNotification)
                      Container(
                        width: 10,
                        height: 10,

                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 6),

                // Message
                if (message != null)
                  Text(
                    message ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                    ),
                  ),

                message == null
                    ? const SizedBox(height: 3)
                    : const SizedBox(height: 12),

                // Footer
                if (time != null && timeAlign == TimeAlignment.bottom)
                  Row(
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.clock,
                        size: 12,
                        color: Colors.grey,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        time!,
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          if (amount != null)
            Container(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                amount ?? '',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),

          if (time != null && timeAlign == TimeAlignment.top)
            Text(time!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
