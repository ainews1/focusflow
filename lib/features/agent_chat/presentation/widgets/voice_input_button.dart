import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

enum _VoiceState { idle, recording, transcribing }

/// A microphone button that records audio and transcribes it via Whisper.
///
/// [onTextReceived] is called with the transcribed text on success.
/// The button has three visual states: idle (mic icon), recording (red pulse),
/// and transcribing (loading spinner).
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
  final _recorder = AudioRecorder();
  _VoiceState _state = _VoiceState.idle;
  String? _recordingPath;
  DateTime? _recordingStartTime;

  @override
  void dispose() {
    _cleanup();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _cleanup() async {
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    if (_recordingPath != null) {
      final file = File(_recordingPath!);
      if (await file.exists()) {
        await file.delete();
      }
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
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission required for voice input'),
          ),
        );
      }
      return;
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/focusflow_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

    setState(() {
      _state = _VoiceState.recording;
      _recordingPath = path;
      _recordingStartTime = DateTime.now();
    });
  }

  Future<void> _stopAndTranscribe() async {
    final path = await _recorder.stop();
    if (path == null || _recordingPath == null) {
      setState(() => _state = _VoiceState.idle);
      return;
    }

    final duration = DateTime.now().difference(_recordingStartTime!);
    if (duration < const Duration(milliseconds: 500)) {
      await File(_recordingPath!).delete().catchError((_) {});
      _recordingPath = null;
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
          const SnackBar(content: Text('Transcription failed. Try again.')),
        );
      }
    } finally {
      if (_recordingPath != null) {
        await File(_recordingPath!).delete().catchError((_) {});
        _recordingPath = null;
      }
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
