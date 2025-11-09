import 'dart:math';

import 'package:built_collection/built_collection.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:vibration/vibration.dart';

extension DurationFormat on Duration {
  String get formatted {
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

extension RandomElement<T> on BuiltSet<T> {
  T randomElement() {
    return elementAt(Random().nextInt(length));
  }
}

class GameFeedback {
  static Future<void> playSuccess() async {
    FlameAudio.play('success.mp3');
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 100);
    }
  }

  static Future<void> playSuccessNoVibrate() async {
    FlameAudio.play('success.mp3');
  }

  static Future<void> playVictory() async {
    FlameAudio.play('victory.mp3');
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 300); // Longer vibration for victory
    }
  }

  static Future<void> playGameOver() async {
    FlameAudio.play('gameover.mp3');
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 500); // Even longer vibration for game over
    }
  }

  static Future<void> playError() async {
    print('GameFeedback.playError() called');
    try {
      await FlameAudio.play('error.mp3');
      print('error.mp3 played');
    } catch (e) {
      print('Error playing error.mp3: $e');
    }

    if (await Vibration.hasVibrator()) {
      try {
        Vibration.vibrate(duration: 400);
        print('Vibration triggered');
      } catch (e) {
        print('Error triggering vibration: $e');
      }
    } else {
      print('Device does not have a vibrator');
    }
  }

  static Future<void> playErrorWithVibrate() async {
    FlameAudio.play('error.mp3');
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 400);
    }
  }
}
