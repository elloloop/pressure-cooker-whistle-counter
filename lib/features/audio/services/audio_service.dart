import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import '../logic/whistle_detector.dart';
import '../../../core/utils/fft_utils.dart';

class AudioState {
  final List<double> fftData;
  final bool isWhistleDetected;

  AudioState({required this.fftData, required this.isWhistleDetected});
}

class AudioService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final WhistleDetector _whistleDetector = WhistleDetector();
  final _audioStateController = StreamController<AudioState>.broadcast();
  StreamSubscription? _recordSubscription;
  Timer? _simulationTimer;

  Stream<AudioState> get audioStateStream => _audioStateController.stream;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  bool _isSimulationMode = false;
  bool get isSimulationMode => _isSimulationMode;

  static const int _sampleRate = 44100;
  static const int _fftSize = 1024;

  final List<double> _audioBuffer = [];
  int _dataCount = 0;
  final Random _random = Random();
  int _silenceChunkCount = 0;
  static const int _silenceThreshold = 30;

  void setSimulationMode(bool enabled) {
    _isSimulationMode = enabled;
    if (_isRecording) {
      stopListening();
      startListening();
    }
  }

  Future<void> startListening() async {
    if (_isRecording) return;
    _isRecording = true;
    if (_isSimulationMode) {
      _startSimulation();
    } else {
      await _startRealRecording();
    }
  }

  Future<void> _startRealRecording() async {
    print('🎤 Requesting microphone permission...');
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      print('❌ Microphone permission denied!');
      _isRecording = false;
      throw Exception('Microphone permission not granted');
    }
    print('✅ Microphone permission granted');
    try {
      if (!await _audioRecorder.hasPermission()) {
        _isRecording = false;
        throw Exception('No microphone permission');
      }
      final stream = await _audioRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
        ),
      );
      _recordSubscription = stream.listen(
        _processAudioData,
        onError: (error) {
          print('❌ Audio stream error: $error');
          stopListening();
        },
      );
      print('🔴 Real recording started at $_sampleRate Hz');
    } catch (e) {
      print('❌ Failed to start recording: $e');
      _isRecording = false;
      rethrow;
    }
  }

  void _startSimulation() {
    print('🧪 Starting SIMULATION MODE...');
    _dataCount = 0;
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      _generateTestAudio();
    });
  }

  Future<void> stopListening() async {
    if (!_isRecording) return;
    _simulationTimer?.cancel();
    _simulationTimer = null;
    try {
      await _audioRecorder.stop();
    } catch (e) {
      print('⚠️ Error stopping recorder: $e');
    }
    await _recordSubscription?.cancel();
    _recordSubscription = null;
    _isRecording = false;
    _audioBuffer.clear();
    _dataCount = 0;
    print('⏹️ Listening stopped');
    _audioStateController.add(AudioState(fftData: [], isWhistleDetected: false));
  }

  void _processAudioData(Uint8List data) {
    _dataCount++;
    if (_dataCount % 100 == 0) {
      print('📊 Received $_dataCount audio chunks (${data.length} bytes)');
    }
    // Convert PCM 16-bit bytes to Int16List
    final int16Data = data.buffer.asInt16List(data.offsetInBytes, data.lengthInBytes ~/ 2);
    // Silence detection
    bool isSilence = true;
    for (var sample in int16Data) {
      if (sample != 0) {
        isSilence = false;
        break;
      }
    }
    if (isSilence && _dataCount % 50 == 0) {
      print('⚠️ WARNING: Received all-zero audio data (Silence). Microphone might not be working on emulator.');
    }
    if (isSilence) {
      _silenceChunkCount++;
      if (_silenceChunkCount >= _silenceThreshold && !_isSimulationMode) {
        print('🔄 Auto-switching to simulation mode due to prolonged silence');
        setSimulationMode(true);
      }
    } else {
      _silenceChunkCount = 0;
    }
    // Add normalized samples to buffer
    for (var sample in int16Data) {
      _audioBuffer.add(sample / 32768.0);
    }
    // Process chunks of FFT size
    while (_audioBuffer.length >= _fftSize) {
      final chunk = _audioBuffer.sublist(0, _fftSize);
      _audioBuffer.removeRange(0, _fftSize);
      _analyzeChunk(chunk);
    }
  }

  void _generateTestAudio() {
    final magnitudes = List<double>.generate(_fftSize ~/ 2, (i) {
      double magnitude = _random.nextDouble() * 20;
      final frequency = i * _sampleRate / _fftSize;
      if (frequency < 500) magnitude += _random.nextDouble() * 30;
      if (_dataCount % 60 == 0 && frequency >= 2000 && frequency <= 3000) {
        magnitude += 100;
      }
      return magnitude;
    });
    _dataCount++;
    final isDetected = _whistleDetector.detect(magnitudes);
    _audioStateController.add(AudioState(fftData: magnitudes, isWhistleDetected: isDetected));
  }

  void _analyzeChunk(List<double> chunk) {
    final windowed = FFTUtils.applyHanningWindow(chunk);
    final magnitudes = FFTUtils.computeMagnitudes(windowed);
    final isDetected = _whistleDetector.detect(magnitudes);
    _audioStateController.add(AudioState(fftData: magnitudes, isWhistleDetected: isDetected));
  }

  void dispose() {
    stopListening();
    _audioStateController.close();
    _audioRecorder.dispose();
  }
}
