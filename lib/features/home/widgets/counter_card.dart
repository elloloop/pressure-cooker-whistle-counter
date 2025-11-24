import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class CounterCard extends StatefulWidget {
  final int count;
  final int threshold;
  final bool isListening;

  const CounterCard({
    super.key,
    required this.count,
    required this.threshold,
    required this.isListening,
  });

  @override
  State<CounterCard> createState() => _CounterCardState();
}

class _CounterCardState extends State<CounterCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border.withOpacity(widget.isListening ? 0.4 : 0.2),
              width: 1,
            ),
            boxShadow: widget.isListening
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.1 * _pulseAnimation.value),
                      blurRadius: 20 * _pulseAnimation.value,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Column(
            children: [
              // Counter
              ShaderMask(
                shaderCallback: (bounds) => AppGradients.text.createShader(bounds),
                child: Text(
                  '${widget.count}',
                  style: AppTextStyles.counter,
                ),
              ),
              
              const SizedBox(height: 24),

              // Progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Progress', style: AppTextStyles.label),
                  Text('${widget.count} / ${widget.threshold}', style: AppTextStyles.label),
                ],
              ),
              const SizedBox(height: 8),
              
              // Progress Bar
              LayoutBuilder(
                builder: (context, constraints) {
                  final progress = (widget.count / widget.threshold).clamp(0.0, 1.0);
                  return Stack(
                    children: [
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 12,
                        width: constraints.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Status
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isListening) ...[
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Listening...',
                      style: AppTextStyles.body.copyWith(color: AppColors.primary),
                    ),
                  ] else
                    Text(
                      'Ready to detect',
                      style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
