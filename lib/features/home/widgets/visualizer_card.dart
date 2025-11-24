import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class VisualizerCard extends StatelessWidget {
  final List<double> fftData;

  const VisualizerCard({super.key, required this.fftData});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 192,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withOpacity(0.2)),
      ),
      child: fftData.isEmpty
          ? Center(
              child: Text(
                'Start detection to see audio visualization',
                style: AppTextStyles.label,
              ),
            )
          : CustomPaint(
              painter: VisualizerPainter(fftData),
            ),
    );
  }
}

class VisualizerPainter extends CustomPainter {
  final List<double> data;

  VisualizerPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()..style = PaintingStyle.fill;
    final barWidth = size.width / 64;
    final gap = 2.0;
    final actualBarWidth = barWidth - gap;

    // Draw center line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      Paint()
        ..color = AppColors.primary.withOpacity(0.3)
        ..strokeWidth = 1,
    );

    // We only take first 64 relevant bins for visualization
    // Assuming data is magnitudes, usually 512 bins for 1024 FFT size.
    // We'll sample evenly.
    final step = (data.length / 64).floor();

    for (int i = 0; i < 64; i++) {
      final index = i * step;
      if (index >= data.length) break;

      double magnitude = data[index];
      // Normalize magnitude with high sensitivity for surrounding noise
      // Divide by 5 to show even quiet sounds
      double normalizedHeight = (magnitude / 5).clamp(0.0, 1.0) * size.height * 0.8;
      
      // Ensure minimum bar height for any non-zero sound
      if (magnitude > 0.5 && normalizedHeight < 4) {
        normalizedHeight = 4;
      }
      
      // Color based on intensity (lowered thresholds)
      if (magnitude > 50) {
        paint.shader = const LinearGradient(
          colors: [AppColors.primaryBright, AppColors.primary],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(Rect.fromLTWH(0, 0, actualBarWidth, normalizedHeight));
        
        // Glow
        paint.maskFilter = const MaskFilter.blur(BlurStyle.outer, 4);
      } else if (magnitude > 20) {
        paint.shader = const LinearGradient(
          colors: [AppColors.primary, Color(0xFF2E9C9D)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(Rect.fromLTWH(0, 0, actualBarWidth, normalizedHeight));
        paint.maskFilter = null;
      } else {
        paint.shader = const LinearGradient(
          colors: [AppColors.primary, Color(0xFF1E6B6C)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(Rect.fromLTWH(0, 0, actualBarWidth, normalizedHeight));
        paint.maskFilter = null;
      }

      final left = i * barWidth;
      final top = size.height - normalizedHeight;
      
      // Draw bar
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, actualBarWidth, normalizedHeight),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant VisualizerPainter oldDelegate) => true;
}
