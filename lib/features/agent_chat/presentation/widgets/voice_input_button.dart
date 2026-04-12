import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_provider/path_provider.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

enum _VoiceState { idle, recording, transcribing }

/// A microphone button that records audio and transcribes it via Groq Whisper.
///
/// On Linux, uses `arecord` for reliable audio capture.
/// On mobile, uses the `record` package (if available).
/// [onTextReceived] is called with the transcribed text on success.
class VoiceInputButton extends StatefulWidget {
  const VoiceInputButton({
    required this.onTextReceived,
    this.disabled = false,
    super.key,
  });

  final ValueChanged<String> onTextReceived;
  final bool disabled;

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  _VoiceState _state = _VoiceState.idle;
  String? _recordingPath;
  DateTime? _recordingStartTime;
  Process? _arecordProcess;

  @override
  void dispose() {
    _stopRecordingProcess();
    _deleteRecording();
    super.dispose();
  }

  void _stopRecordingProcess() {
    _arecordProcess?.kill();
    _arecordProcess = null;
  }

  void _deleteRecording() {
    if (_recordingPath != null) {
      try {
        File(_recordingPath!).deleteSync();
      } catch (_) {}
      _recordingPath = null;
    }
  }

  Future<void> _onTap() async {
    switch (_state) {
      case _VoiceState.idle:
        await _startRecording();
      case _VoiceState.recording:
        await _stopAndTranscribe();
      case _VoiceState.transcribing:
        break;
    }
  }

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/focusflow_voice_${DateTime.now().millisecondsSinceEpoch}.wav';

    try {
      // Use arecord on Linux for reliable audio capture.
      _arecordProcess = await Process.start(
        'arecord',
        [
          '-f', 'S16_LE', // 16-bit signed little-endian
          '-r', '16000', // 16kHz sample rate (good for speech)
          '-c', '1', // mono
          '-t', 'wav', // WAV format
          path,
        ],
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Audio recording not available. Install alsa-utils.',
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _state = _VoiceState.recording;
      _recordingPath = path;
      _recordingStartTime = DateTime.now();
    });
  }

  Future<void> _stopAndTranscribe() async {
    // Stop arecord by sending SIGINT (like Ctrl+C).
    _arecordProcess?.kill(ProcessSignal.sigint);
    // Wait a moment for the file to be finalized.
    await _arecordProcess?.exitCode.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _arecordProcess?.kill();
        return -1;
      },
    );
    _arecordProcess = null;

    if (_recordingPath == null || !File(_recordingPath!).existsSync()) {
      setState(() => _state = _VoiceState.idle);
      return;
    }

    // Discard recordings shorter than 0.5 seconds.
    final duration = DateTime.now().difference(_recordingStartTime!);
    if (duration < const Duration(milliseconds: 500)) {
      _deleteRecording();
      setState(() => _state = _VoiceState.idle);
      return;
    }

    // Check file has actual audio data (header is 44 bytes for WAV).
    final fileSize = File(_recordingPath!).lengthSync();
    if (fileSize < 1000) {
      _deleteRecording();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No audio captured. Try again.')),
        );
      }
      setState(() => _state = _VoiceState.idle);
      return;
    }

    setState(() => _state = _VoiceState.transcribing);

    try {
      final whisper = getIt<WhisperService>();
      final locale = Localizations.localeOf(context).languageCode;
      final text = await whisper.transcribe(_recordingPath!, language: locale);
      if (mounted) {
        widget.onTextReceived(text);
      }
    } on WhisperTranscriptionFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Transcription failed: $e')),
        );
      }
    } finally {
      _deleteRecording();
      if (mounted) {
        setState(() => _state = _VoiceState.idle);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (_state) {
      _VoiceState.transcribing => SizedBox(
          width: 40,
          height: 40,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: colorScheme.primary,
            ),
          ),
        ),
      _VoiceState.recording => IconButton(
          onPressed: _onTap,
          icon: const Icon(Icons.mic)
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.2, 1.2),
                duration: 600.ms,
              )
              .then()
              .scale(
                begin: const Offset(1.2, 1.2),
                end: const Offset(1, 1),
                duration: 600.ms,
              ),
          color: colorScheme.error,
          tooltip: 'Stop recording',
        ),
      _VoiceState.idle => IconButton(
          onPressed: widget.disabled ? null : _onTap,
          icon: const Icon(Icons.mic),
          tooltip: 'Voice input',
        ),
    };
  }
}
