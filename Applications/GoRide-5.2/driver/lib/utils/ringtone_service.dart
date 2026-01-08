import 'package:just_audio/just_audio.dart';
import 'dart:async';
import 'dart:developer';

class RingtoneService {
  static AudioPlayer? _audioPlayer;
  static bool _isPlaying = false;
  static Timer? _timeoutTimer;
  static StreamSubscription? _playerStateSubscription;
  static int _playCount = 0;
  static const int maxPlayCount = 3;

  // Start playing ringtone (plays 3 times) when new order arrives
  static Future<void> startRinging() async {
    if (_isPlaying) {
      log("🔔 Ringtone already playing");
      return; // Already playing
    }
    
    try {
      log("🔔 Starting ringtone...");
      
      // Dispose any existing player first
      await stopRinging();
      
      _audioPlayer = AudioPlayer();
      _playCount = 0;
      
      // Load audio file from assets
      await _audioPlayer!.setAsset('assets/audio/mixkit-happy-bells-notification-937.mp3');
      
      // Listen for when audio completes
      _playerStateSubscription = _audioPlayer!.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed && _isPlaying) {
          _playCount++;
          if (_playCount < maxPlayCount) {
            // Replay
            _audioPlayer!.seek(Duration.zero);
            _audioPlayer!.play();
          } else {
            // Stop after 3 plays
            log("🔔 Ringtone played $_playCount times - stopping");
            stopRinging();
          }
        }
      });
      
      // Set max volume
      await _audioPlayer!.setVolume(1.0);
      
      // Start playing
      await _audioPlayer!.play();
      _isPlaying = true;
      
      // Auto-stop after 30 seconds if driver doesn't respond
      _timeoutTimer = Timer(const Duration(seconds: 30), () {
        if (_isPlaying) {
          log("⏰ Ringtone timeout - auto stopping");
          stopRinging();
        }
      });
      
      log("✅ Ringtone started successfully");
    } catch (e) {
      log("❌ Error playing ringtone: $e");
      _isPlaying = false;
      _playCount = 0;
    }
  }

  // Stop playing ringtone (called when driver accepts/rejects)
  static Future<void> stopRinging() async {
    // Prevent concurrent stop calls
    if (!_isPlaying && _audioPlayer == null) {
      return; // Already stopped
    }
    
    try {
      log("🔇 Stopping ringtone...");
      
      // Set flag first to prevent concurrent calls
      _isPlaying = false;
      
      // Cancel timeout timer first
      _timeoutTimer?.cancel();
      _timeoutTimer = null;
      
      // Cancel stream subscription
      try {
        await _playerStateSubscription?.cancel();
      } catch (e) {
        log("Error canceling subscription: $e");
      }
      _playerStateSubscription = null;
      
      // Stop and dispose player
      final player = _audioPlayer;
      _audioPlayer = null; // Clear reference first to prevent concurrent access
      
      if (player != null) {
        try {
          await player.stop();
        } catch (e) {
          log("Error stopping audio: $e");
        }
        try {
          await player.dispose();
        } catch (e) {
          log("Error disposing audio: $e");
        }
      }
      
      _playCount = 0;
      
      log("✅ Ringtone stopped successfully");
    } catch (e) {
      log("❌ Error stopping ringtone: $e");
      // Force reset even if there's an error
      _audioPlayer = null;
      _isPlaying = false;
      _playCount = 0;
      _timeoutTimer?.cancel();
      _timeoutTimer = null;
      try {
        await _playerStateSubscription?.cancel();
      } catch (_) {}
      _playerStateSubscription = null;
    }
  }

  // Check if currently ringing
  static bool isRinging() {
    return _isPlaying;
  }

  // Dispose resources (call when app closes)
  static Future<void> dispose() async {
    await stopRinging();
  }
}

