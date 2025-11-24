import 'package:audioplayers/audioplayers.dart';

class BeepGenerator {
  static final AudioPlayer _player = AudioPlayer();
  
  static Future<void> playBeep() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(1.0);
    
    // Play a simple beep sound from a reliable source
    // Using a data URL for a 1kHz tone
    await _player.play(UrlSource(
      'https://actions.google.com/sounds/v1/alarms/beep_short.ogg'
    ));
  }
  
  static Future<void> stopBeep() async {
    await _player.stop();
  }
  
  static void dispose() {
    _player.dispose();
  }
}
