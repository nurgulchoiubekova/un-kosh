import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

typedef VoiceRecorderFactory = VoiceAudioRecorderService Function();
typedef VoicePlayerFactory = VoiceAudioPlayerService Function();

/// Global overridable factories (defaulting to real hardware `record` and `just_audio`
/// implementations, and injectable in widget tests).
abstract final class VoiceAudioDependencies {
  static VoiceRecorderFactory recorderFactory =
      RealVoiceAudioRecorderService.new;
  static VoicePlayerFactory playerFactory = RealVoiceAudioPlayerService.new;

  static void resetToReal() {
    recorderFactory = RealVoiceAudioRecorderService.new;
    playerFactory = RealVoiceAudioPlayerService.new;
  }
}

/// Cross-platform 16kHz Mono WAV audio recorder contract.
abstract interface class VoiceAudioRecorderService {
  Future<bool> hasPermission();

  /// Starts recording 16kHz Mono WAV into a temporary `.wav` file and returns the path.
  Future<String> startWav16kMonoRecording({String prefix = 'unkosh'});

  /// Real-time microphone amplitude stream (dBFS).
  Stream<Amplitude> onAmplitudeChanged(Duration interval);

  Future<void> pause();

  Future<void> resume();

  /// Stops recording and returns the finalized `.wav` file path.
  Future<String?> stop();

  /// Deletes a temporary `.wav` file when discarding or re-recording.
  Future<void> deleteRecordingFile(String? filePath);

  Future<void> dispose();
}

/// Real hardware implementation backed by `package:record` (`AudioRecorder`)
/// and `package:path_provider`.
class RealVoiceAudioRecorderService implements VoiceAudioRecorderService {
  AudioRecorder? _recorder;
  String? _activeFilePath;

  AudioRecorder get _instance => _recorder ??= AudioRecorder();

  static const RecordConfig wav16kMonoConfig = RecordConfig(
    encoder: AudioEncoder.wav,
    sampleRate: 16000,
    numChannels: 1,
  );

  @override
  Future<bool> hasPermission() {
    return _instance.hasPermission();
  }

  @override
  Future<String> startWav16kMonoRecording({String prefix = 'unkosh'}) async {
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = p.join(tempDir.path, '${prefix}_16k_$timestamp.wav');
    _activeFilePath = filePath;

    await _instance.start(wav16kMonoConfig, path: filePath);
    return filePath;
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) {
    return _instance.onAmplitudeChanged(interval);
  }

  @override
  Future<void> pause() {
    return _instance.pause();
  }

  @override
  Future<void> resume() {
    return _instance.resume();
  }

  @override
  Future<String?> stop() async {
    if (_recorder == null) return _activeFilePath;
    final stoppedPath = await _recorder!.stop();
    return stoppedPath ?? _activeFilePath;
  }

  @override
  Future<void> deleteRecordingFile(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore cleanup errors on already-removed temporary files.
    }
  }

  @override
  Future<void> dispose() async {
    final rec = _recorder;
    _recorder = null;
    if (rec != null) {
      await rec.dispose();
    }
  }
}

/// Playback snapshot emitted by [VoiceAudioPlayerService].
class VoicePlaybackState {
  const VoicePlaybackState({
    required this.isPlaying,
    required this.isCompleted,
  });

  final bool isPlaying;
  final bool isCompleted;
}

/// Cross-platform audio player contract for local `.wav` & remote `audio_url` playback.
abstract interface class VoiceAudioPlayerService {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<VoicePlaybackState> get playbackStateStream;

  Future<Duration?> setFilePath(String filePath);
  Future<Duration?> setAudioUrl(String url);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> dispose();
}

/// Real playback implementation backed by `package:just_audio` (`AudioPlayer`).
class RealVoiceAudioPlayerService implements VoiceAudioPlayerService {
  AudioPlayer? _player;

  AudioPlayer get _instance => _player ??= AudioPlayer();

  @override
  Stream<Duration> get positionStream => _instance.positionStream;

  @override
  Stream<Duration?> get durationStream => _instance.durationStream;

  @override
  Stream<VoicePlaybackState> get playbackStateStream =>
      _instance.playerStateStream.map((state) {
        final completed = state.processingState == ProcessingState.completed;
        return VoicePlaybackState(
          isPlaying: state.playing && !completed,
          isCompleted: completed,
        );
      });

  @override
  Future<Duration?> setFilePath(String filePath) {
    return _instance.setFilePath(filePath);
  }

  @override
  Future<Duration?> setAudioUrl(String url) {
    return _instance.setUrl(url);
  }

  @override
  Future<void> play() {
    return _instance.play();
  }

  @override
  Future<void> pause() {
    return _instance.pause();
  }

  @override
  Future<void> stop() {
    return _instance.stop();
  }

  @override
  Future<void> seek(Duration position) {
    return _instance.seek(position);
  }

  @override
  Future<void> dispose() async {
    final p = _player;
    _player = null;
    if (p != null) {
      await p.dispose();
    }
  }
}

/// Amplitude & waveform conversion utilities.
abstract final class WaveformUtils {
  /// Maps real microphone dBFS (`-55.0 .. 0.0`) into visual bar height (`minHeight .. maxHeight`).
  static double dbToBarHeight(
    double dbFs, {
    double minHeight = 8.0,
    double maxHeight = 56.0,
  }) {
    if (!dbFs.isFinite) return minHeight;
    final clamped = dbFs.clamp(-55.0, 0.0);
    final normalized = (clamped + 55.0) / 55.0;
    return minHeight + normalized * (maxHeight - minHeight);
  }

  /// Resamples captured amplitude samples into [targetCount] timeline bars.
  static List<double> resampleBars(
    List<double> rawNormalizedSamples,
    int targetCount, {
    double minHeight = 8.0,
    double maxHeight = 48.0,
  }) {
    if (rawNormalizedSamples.isEmpty) {
      const defaults = [
        0.35,
        0.55,
        0.80,
        0.50,
        0.92,
        0.65,
        0.42,
        0.75,
        0.88,
        0.58,
      ];
      return List<double>.generate(targetCount, (i) {
        final ratio = defaults[i % defaults.length];
        return minHeight + ratio * (maxHeight - minHeight);
      });
    }

    return List<double>.generate(targetCount, (index) {
      final start = (index * rawNormalizedSamples.length) ~/ targetCount;
      final end = ((index + 1) * rawNormalizedSamples.length) ~/ targetCount;
      double peak = 0.0;
      if (end <= start) {
        peak =
            rawNormalizedSamples[start.clamp(
              0,
              rawNormalizedSamples.length - 1,
            )];
      } else {
        for (var i = start; i < end; i++) {
          if (rawNormalizedSamples[i] > peak) {
            peak = rawNormalizedSamples[i];
          }
        }
      }
      final clamped = peak.clamp(0.0, 1.0);
      return minHeight + clamped * (maxHeight - minHeight);
    });
  }
}
