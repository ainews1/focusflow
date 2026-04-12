import 'dart:io';

import 'package:flutter/material.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

/// A microphone button that records audio via pw-record and transcribes via Groq.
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
  bool _isRecording = false;
  bool _isTranscribing = false;
  Process? _process;
  String? _filePath;

  @override
  void dispose() {
    _killProcess();
    super.dispose();
  }

  void _killProcess() {
    try {
      _process?.kill(ProcessSignal.sigint);
    } catch (_) {}
    _process = null;
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 4),
      ));
  }

  Future<void> _handleTap() async {
    if (_isTranscribing) return;

    if (!_isRecording) {
      // === START RECORDING ===
      final path = '/tmp/focusflow_rec_${DateTime.now().millisecondsSinceEpoch}.wav';

      try {
        final process = await Process.start('pw-record', [
          '--format=s16',
          '--rate=16000',
          '--channels=1',
          path,
        ]);
        process.stdout.drain<void>();
        process.stderr.drain<void>();

        _process = process;
        _filePath = path;
        setState(() => _isRecording = true);
      } catch (e) {
        _snack('Cannot start recording: $e');
      }
    } else {
      // === STOP RECORDING & TRANSCRIBE ===
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });

      // Stop pw-record
      try {
        _process?.kill(ProcessSignal.sigint);
        await _process?.exitCode.timeout(
          const Duration(seconds: 3),
          onTimeout: () { _process?.kill(); return -1; },
        );
      } catch (_) {}
      _process = null;

      // Wait for file to be finalized
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final path = _filePath;
      _filePath = null;

      if (path == null) {
        _snack('Error: no file path');
        setState(() => _isTranscribing = false);
        return;
      }

      final file = File(path);
      if (!file.existsSync()) {
        _snack('Error: recording file not found at $path');
        setState(() => _isTranscribing = false);
        return;
      }

      final size = file.lengthSync();
      if (size < 1000) {
        _snack('Error: recording too small ($size bytes). Speak longer.');
        try { file.deleteSync(); } catch (_) {}
        setState(() => _isTranscribing = false);
        return;
      }

      // Transcribing silently — errors shown via snackbar.

      try {
        final whisper = getIt<WhisperService>();
        final locale = Localizations.localeOf(context).languageCode;
        final text = await whisper.transcribe(path, language: locale);

        if (mounted && text.isNotEmpty) {
          widget.onTextReceived(text);
          // Text inserted into field silently.
        } else {
          _snack('Error: empty transcription result');
        }
      } on WhisperTranscriptionFailure catch (e) {
        _snack(e.message);
      } catch (e) {
        _snack('Transcription error: $e');
      } finally {
        try { File(path).deleteSync(); } catch (_) {}
        if (mounted) setState(() => _isTranscribing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isTranscribing) {
      return SizedBox(
        width: 40,
        height: 40,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: colorScheme.primary,
          ),
        ),
      );
    }

    if (_isRecording) {
      return IconButton(
        onPressed: _handleTap,
        icon: Icon(Icons.stop_circle, color: colorScheme.error, size: 28),
        tooltip: 'Stop recording',
      );
    }

    return IconButton(
      onPressed: widget.disabled ? null : _handleTap,
      icon: const Icon(Icons.mic),
      tooltip: 'Voice input',
    );
  }
}
