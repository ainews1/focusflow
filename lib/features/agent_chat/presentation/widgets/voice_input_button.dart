import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

/// A microphone button that records audio and transcribes via Groq Whisper.
///
/// On Linux uses pw-record (PipeWire native).
/// On Android/iOS/Windows uses the record package.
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

  // Linux: pw-record process
  Process? _process;

  // Mobile/Windows: record package
  AudioRecorder? _recorder;

  String? _filePath;

  @override
  void dispose() {
    _stopAll();
    _recorder?.dispose();
    super.dispose();
  }

  void _stopAll() {
    try { _process?.kill(ProcessSignal.sigint); } catch (_) {}
    _process = null;
  }

  bool get _isLinux => !kIsWeb && Platform.isLinux;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 4)));
  }

  Future<void> _handleTap() async {
    if (_isTranscribing) return;

    try {
      if (!_isRecording) {
        await _startRecording();
      } else {
        await _stopAndTranscribe();
      }
    } catch (e) {
      _snack('Voice error: $e');
      _stopAll();
      if (mounted) setState(() { _isRecording = false; _isTranscribing = false; });
    }
  }

  // ---------------------------------------------------------------------------
  // Start recording
  // ---------------------------------------------------------------------------

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    final ext = _isLinux ? 'wav' : 'm4a';
    final path = '${dir.path}/focusflow_rec_${DateTime.now().millisecondsSinceEpoch}.$ext';

    if (_isLinux) {
      await _startLinuxRecording(path);
    } else {
      await _startMobileRecording(path);
    }

    _filePath = path;
    setState(() => _isRecording = true);
  }

  Future<void> _startLinuxRecording(String path) async {
    final process = await Process.start('pw-record', [
      '--format=s16', '--rate=16000', '--channels=1', path,
    ]);
    process.stdout.drain<void>();
    process.stderr.drain<void>();
    _process = process;
  }

  Future<void> _startMobileRecording(String path) async {
    _recorder ??= AudioRecorder();
    if (!await _recorder!.hasPermission()) {
      _snack('Microphone permission required');
      return;
    }
    await _recorder!.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
  }

  // ---------------------------------------------------------------------------
  // Stop recording & transcribe
  // ---------------------------------------------------------------------------

  Future<void> _stopAndTranscribe() async {
    setState(() { _isRecording = false; _isTranscribing = true; });

    if (_isLinux) {
      await _stopLinux();
    } else {
      await _stopMobile();
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));

    final path = _filePath;
    _filePath = null;

    if (path == null || !File(path).existsSync()) {
      _snack('Recording file not found');
      setState(() => _isTranscribing = false);
      return;
    }

    final size = File(path).lengthSync();
    if (size < 1000) {
      _snack('Recording too short. Speak longer.');
      try { File(path).deleteSync(); } catch (_) {}
      setState(() => _isTranscribing = false);
      return;
    }

    try {
      final whisper = getIt<WhisperService>();
      final locale = Localizations.localeOf(context).languageCode;
      final text = await whisper.transcribe(path, language: locale);
      if (mounted && text.isNotEmpty) {
        widget.onTextReceived(text);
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

  Future<void> _stopLinux() async {
    try {
      _process?.kill(ProcessSignal.sigint);
      await _process?.exitCode.timeout(
        const Duration(seconds: 3),
        onTimeout: () { _process?.kill(); return -1; },
      );
    } catch (_) {}
    _process = null;
  }

  Future<void> _stopMobile() async {
    try { await _recorder?.stop(); } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isTranscribing) {
      return SizedBox(
        width: 40, height: 40,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: CircularProgressIndicator(strokeWidth: 2.5, color: colorScheme.primary),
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
