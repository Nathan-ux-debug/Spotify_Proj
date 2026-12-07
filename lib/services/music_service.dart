
import 'package:audioplayers/audioplayers.dart';

class MusicService {
  static final AudioPlayer player = AudioPlayer();

  static String currentTitle = "The Man Who Can't Be Moved";
  static String currentArtist = "Joshua Tamayo";
  static String currentImage = "joshua.jpg";

  static bool isPlaying = false;

  static Future<void> playMusic() async {
    await player.play(
      AssetSource('music/Song1.mp3'),
    );
  }

  static Future<void> pauseMusic() async {
    await player.pause();
  }

  static Future<void> resumeMusic() async {
    await player.resume();
  }
}
