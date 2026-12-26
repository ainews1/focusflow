import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays the beep that marks the end of a focus session.
final timerSoundProvider = Provider<Future<void> Function()>((ref) {
  AudioPlayer? player;
  ref.onDispose(() => player?.dispose());

  return () async {
    try {
      final p = player ??= AudioPlayer();
      await p.play(
        AssetSource('sounds/timer_done.wav'),
        // Lower the user's music for the beep instead of stopping it.
        ctx: AudioContextConfig(
          focus: AudioContextConfigFocus.duckOthers,
        ).build(),
      );
    } catch (e) {
      // A missing audio device must not break the timer.
      debugPrint('Timer sound failed: $e');
    }
  };
});
