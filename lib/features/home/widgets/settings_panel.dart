import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SettingsPanel extends StatefulWidget {
  final int threshold;
  final ValueChanged<int> onThresholdChanged;
  final VoidCallback onReset;
  final bool isSimulated;
  final ValueChanged<bool> onSimulationChanged;

  const SettingsPanel({
    super.key,
    required this.threshold,
    required this.onThresholdChanged,
    required this.onReset,
    required this.isSimulated,
    required this.onSimulationChanged,
  });

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.threshold.toString());
  }

  @override
  void didUpdateWidget(SettingsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.threshold != widget.threshold) {
      _controller.text = widget.threshold.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _incrementThreshold() {
    if (widget.threshold < 20) {
      widget.onThresholdChanged(widget.threshold + 1);
    }
  }

  void _decrementThreshold() {
    if (widget.threshold > 1) {
      widget.onThresholdChanged(widget.threshold - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Whistle Threshold', style: AppTextStyles.label),
          const SizedBox(height: 12),
          
          // Threshold selector with increment/decrement buttons
          Row(
            children: [
              // Decrement button
              GestureDetector(
                onTap: _decrementThreshold,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    color: AppColors.surface,
                  ),
                  child: const Icon(Icons.remove, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              
              // Current value display
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    color: AppColors.surface,
                  ),
                  child: Center(
                    child: Text(
                      '${widget.threshold} whistles',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Increment button
              GestureDetector(
                onTap: _incrementThreshold,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    color: AppColors.surface,
                  ),
                  child: const Icon(Icons.add, color: AppColors.primary),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Tap + or - to adjust threshold (1-20)',
              style: AppTextStyles.label.copyWith(fontSize: 12),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Simulation Mode Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Simulation Mode',
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Use generated audio',
                      style: AppTextStyles.label.copyWith(fontSize: 10),
                    ),
                  ],
                ),
                Switch(
                  value: widget.isSimulated,
                  onChanged: widget.onSimulationChanged,
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          
          // Reset button
          GestureDetector(
            onTap: widget.onReset,
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  'Reset Counter',
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
