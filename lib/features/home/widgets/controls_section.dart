import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ControlsSection extends StatelessWidget {
  final bool isListening;
  final VoidCallback onToggleListening;
  final VoidCallback onToggleSettings;

  const ControlsSection({
    super.key,
    required this.isListening,
    required this.onToggleListening,
    required this.onToggleSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onToggleListening,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isListening ? Icons.mic_off : Icons.mic,
                      color: AppColors.background,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isListening ? 'Stop Listening' : 'Start Listening',
                      style: AppTextStyles.button,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: onToggleSettings,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
              ),
              color: Colors.transparent,
            ),
            child: const Center(
              child: Icon(
                Icons.settings,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
