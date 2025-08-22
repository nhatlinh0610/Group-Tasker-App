import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playSendSound() async {
    await _player.play(AssetSource('sounds/send.mp3'));
  }

  // static Future<void> playReceiveSound() async {
  //   await _player.play(AssetSource('sounds/receive.mp3'));
  // }
}
