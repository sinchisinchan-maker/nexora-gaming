import 'package:flutter/material.dart';
import '../theme/nexora_colors.dart';
import '../theme/nexora_typography.dart';

class NexoraEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NexoraEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: NexoraColors.cardBackground,
                shape: BoxShape.circle,
                border: Border.all(color: NexoraColors.border),
              ),
              child: Icon(icon, size: 36, color: NexoraColors.primaryAccent),
            ),
            const SizedBox(height: 16),
            Text(title, style: NexoraTypography.titleSmall(), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(subtitle, style: NexoraTypography.bodyMuted(), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class NexoraErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const NexoraErrorState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return NexoraEmptyState(
      icon: Icons.error_outline_rounded,
      title: 'Connection Interrupted',
      subtitle: message,
      actionLabel: onRetry != null ? 'Retry' : null,
      onAction: onRetry,
    );
  }
}
