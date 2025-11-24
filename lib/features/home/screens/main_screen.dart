import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
// import 'package:vibration/vibration.dart';
import '../../../../core/theme/app_theme.dart';
import '../../audio/services/audio_service.dart';
import '../widgets/counter_card.dart';
import '../widgets/visualizer_card.dart';
import '../widgets/controls_section.dart';
import '../widgets/settings_panel.dart';
import '../widgets/alert_modal.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AudioService _audioService = AudioService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  int _whistleCount = 0;
  int _threshold = 2; // Default threshold
  bool _showSettings = false;
  bool _isSimulated = false; // Default to real audio
  List<double> _fftData = [];
  StreamSubscription? _audioSubscription;

  @override
  void initState() {
    super.initState();
    _audioSubscription = _audioService.audioStateStream.listen(_onAudioState);
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _audioService.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onAudioState(AudioState state) {
    setState(() {
      _fftData = state.fftData;
    });

    if (state.isWhistleDetected) {
      _incrementCounter();
    }
  }

  void _incrementCounter() {
    setState(() {
      _whistleCount++;
    });

    if (_whistleCount >= _threshold) {
      _triggerAlert();
    }
  }

  Future<void> _triggerAlert() async {
    // Stop listening
    await _audioService.stopListening();
    
    // Start continuous buzzing sound (looping)
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.setVolume(1.0);
    
    // Play a beep tone from Google's sound library (reliable)
    await _audioPlayer.play(UrlSource(
      'https://actions.google.com/sounds/v1/alarms/beep_short.ogg'
    ));

    if (!mounted) return;

    // Show Modal
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertModal(
        count: _whistleCount,
        threshold: _threshold,
        onAcknowledge: _resetAndDismiss,
      ),
    );
  }

  void _resetAndDismiss() async {
    // Stop the buzzing sound
    await _audioPlayer.stop();
    
    if (!mounted) return;
    Navigator.of(context).pop();
    setState(() {
      _whistleCount = 0;
    });
  }

  void _toggleListening() async {
    print('🔘 Toggle button clicked! Current state: ${_audioService.isRecording}');
    try {
      if (_audioService.isRecording) {
        print('⏹️ Stopping audio service...');
        await _audioService.stopListening();
        setState(() {}); // Update UI
      } else {
        print('▶️ Starting audio service...');
        // Stop any playing alert sound before starting detection
        await _audioPlayer.stop();
        await _audioService.startListening();
        setState(() {}); // Update UI
      }
    } catch (e) {
      print('❌ Error in _toggleListening: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradients
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: const BoxDecoration(
                gradient: AppGradients.background,
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: const BoxDecoration(
                gradient: AppGradients.background,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Header
                  ShaderMask(
                    shaderCallback: (bounds) => AppGradients.text.createShader(bounds),
                    child: Text('WhistleWatch', style: AppTextStyles.display.copyWith(fontSize: 40)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Advanced Real-Time Whistle Detection',
                    style: AppTextStyles.subtitle,
                  ),
                  const SizedBox(height: 32),

                  // Counter Card
                  CounterCard(
                    count: _whistleCount,
                    threshold: _threshold,
                    isListening: _audioService.isRecording,
                  ),
                  const SizedBox(height: 24),

                  // Visualizer
                  VisualizerCard(fftData: _fftData),
                  const SizedBox(height: 24),

                  // Controls
                  ControlsSection(
                    isListening: _audioService.isRecording,
                    onToggleListening: _toggleListening,
                    onToggleSettings: () {
                      setState(() {
                        _showSettings = !_showSettings;
                      });
                    },
                  ),
                  
                  // Settings Panel
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: _showSettings
                        ? Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: SettingsPanel(
                              threshold: _threshold,
                              onThresholdChanged: (val) => setState(() => _threshold = val),
                              isSimulated: _isSimulated,
                              onSimulationChanged: (val) {
                                setState(() {
                                  _isSimulated = val;
                                  _audioService.setSimulationMode(val);
                                });
                              },
                              onReset: () {
                                setState(() {
                                  _whistleCount = 0;
                                  _showSettings = false; // Hide settings after reset
                                });
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 32),

                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.volume_up, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('Detects whistles between 1-4 kHz', style: AppTextStyles.label),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Works best in quiet environments', style: AppTextStyles.label.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
