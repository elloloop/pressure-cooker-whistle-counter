import 'dart:math';

class WhistleDetector {
  final double sampleRate;
  final int fftSize;
  final double minFrequency;
  final double maxFrequency;
  final double intensityThreshold;
  
  DateTime? _lastDetectionTime;
  final Duration cooldown = const Duration(seconds: 1);

  WhistleDetector({
    this.sampleRate = 44100,
    this.fftSize = 1024,
    this.minFrequency = 2000, // Increased to 2kHz to ignore human voice
    this.maxFrequency = 4000,
    this.intensityThreshold = 40, // Slightly lower for better sensitivity
  });

  bool detect(List<double> fftData) {
    if (fftData.isEmpty) return false;

    // Calculate frequency resolution
    final double binSize = sampleRate / fftSize;
    final int minBin = (minFrequency / binSize).ceil();
    final int maxBin = (maxFrequency / binSize).floor();

    if (minBin >= fftData.length || maxBin >= fftData.length) return false;

    // Find peak intensity in the whistle range
    double maxIntensity = 0;
    int peakBin = -1;

    for (int i = minBin; i <= maxBin; i++) {
      if (fftData[i] > maxIntensity) {
        maxIntensity = fftData[i];
        peakBin = i;
      }
    }

    // Debug: Print max intensity for troubleshooting
    if (maxIntensity > 10) {
      print('Max intensity in whistle range: $maxIntensity (threshold: $intensityThreshold)');
    }

    // Check if intensity meets threshold
    if (maxIntensity > intensityThreshold) {
      final now = DateTime.now();
      if (_lastDetectionTime == null || 
          now.difference(_lastDetectionTime!) > cooldown) {
        _lastDetectionTime = now;
        print('🎵 WHISTLE DETECTED! Intensity: $maxIntensity at bin $peakBin');
        return true;
      }
    }

    return false;
  }
}
