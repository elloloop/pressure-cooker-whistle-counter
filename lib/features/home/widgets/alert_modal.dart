import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class AlertModal extends StatelessWidget {
  final int count;
  final int threshold;
  final VoidCallback onAcknowledge;

  const AlertModal({
    super.key,
    required this.count,
    required this.threshold,
    required this.onAcknowledge,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBright.withOpacity(0.2),
              blurRadius: 60,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with glow
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary,
                    blurRadius: 40,
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_active,
                size: 64,
                color: AppColors.primaryBright,
              ),
            ),
            const SizedBox(height: 24),
            
            ShaderMask(
              shaderCallback: (bounds) => AppGradients.text.createShader(bounds),
              child: Text(
                'Alert Triggered!',
                style: AppTextStyles.title,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Whistle threshold reached',
              style: AppTextStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '$count / $threshold whistles detected',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            
            GestureDetector(
              onTap: onAcknowledge,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Acknowledge & Reset',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
