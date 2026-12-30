import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

/// A microphone button that records audio and transcribes via Groq Whisper.
///
/// On Linux uses pw-record (PipeWire native).
/// Everywhere else it uses the record package.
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

class _VoiceInputButtonState extends State<VoiceInputButton>
    with WidgetsBindingObserver {
  bool _isRecording = false;
  bool _isTranscribing = false;

  // Linux: pw-record process
  Process? _process;

  // Mobile/Windows: record package
  AudioRecorder? _recorder;

  String? _filePath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// The microphone must not stay on once the app is out of sight.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused || !_isRecording) return;
    setState(() => _isRecording = false);
    unawaited(_discardRecording());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_discardRecording());
    super.dispose();
  }

  /// Leaving mid-recording must not keep the audio on disk.
  Future<void> _discardRecording() async {
    final recorder = _recorder;
    final path = _filePath;
    _recorder = null;
    _filePath = null;
    _stopAll();
    try {
      await recorder?.stop();
      await recorder?.dispose();
    } catch (_) {}
    if (path != null) _deleteFile(path);
  }

  static void _deleteFile(String path) {
    try {
      File(path).deleteSync();
    } catch (_) {}
  }

  /// Removes recordings left behind when the app was killed.
  static Future<void> _deleteOldRecordings(Directory dir) async {
    try {
      await for (final entry in dir.list()) {
        if (entry is File &&
            entry.uri.pathSegments.last.startsWith('focusflow_rec_')) {
          _deleteFile(entry.path);
        }
      }
    } catch (_) {}
  }

  void _stopAll() {
    try {
      _process?.kill(ProcessSignal.sigint);
    } catch (_) {}
    _process = null;
  }

  bool get _isLinux => !kIsWeb && Platform.isLinux;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
          SnackBar(content: Text(msg), duration: const Duration(seconds: 4)));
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
      if (mounted) _snack(context.l10n.voiceError('$e'));
      _stopAll();
      if (mounted)
        setState(() {
          _isRecording = false;
          _isTranscribing = false;
        });
    }
  }

  // ---------------------------------------------------------------------------
  // Start recording
  // ---------------------------------------------------------------------------

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    await _deleteOldRecordings(dir);
    final ext = _isLinux ? 'wav' : 'm4a';
    final path =
        '${dir.path}/focusflow_rec_${DateTime.now().millisecondsSinceEpoch}.$ext';

    // Set first, so leaving the page while the recorder starts cleans up too.
    _filePath = path;
    if (_isLinux) {
      await _startLinuxRecording(path);
    } else if (!await _startMobileRecording(path)) {
      _filePath = null;
      return;
    }

    if (!mounted) {
      _filePath = path;
      await _discardRecording();
      return;
    }
    setState(() => _isRecording = true);
  }

  Future<void> _startLinuxRecording(String path) async {
    final process = await Process.start('pw-record', [
      '--format=s16',
      '--rate=16000',
      '--channels=1',
      path,
    ]);
    process.stdout.drain<void>();
    process.stderr.drain<void>();
    _process = process;
  }

  Future<bool> _startMobileRecording(String path) async {
    _recorder ??= AudioRecorder();
    if (!await _recorder!.hasPermission()) {
      if (mounted) _snack(context.l10n.micPermission);
      return false;
    }
    await _recorder!.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    return true;
  }

  // ---------------------------------------------------------------------------
  // Stop recording & transcribe
  // ---------------------------------------------------------------------------

  Future<void> _stopAndTranscribe() async {
    setState(() {
      _isRecording = false;
      _isTranscribing = true;
    });

    if (_isLinux) {
      await _stopLinux();
    } else {
      await _stopMobile();
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));

    final path = _filePath;
    _filePath = null;
    if (!mounted) {
      if (path != null) _deleteFile(path);
      return;
    }
    final l10n = context.l10n;

    if (path == null || !File(path).existsSync()) {
      _snack(l10n.recordingNotFound);
      setState(() => _isTranscribing = false);
      return;
    }

    final size = File(path).lengthSync();
    if (size < 1000) {
      _snack(l10n.recordingTooShort);
      _deleteFile(path);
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
      _snack(l10n.transcriptionError('$e'));
    } finally {
      _deleteFile(path);
      if (mounted) setState(() => _isTranscribing = false);
    }
  }

  Future<void> _stopLinux() async {
    try {
      _process?.kill(ProcessSignal.sigint);
      await _process?.exitCode.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          _process?.kill();
          return -1;
        },
      );
    } catch (_) {}
    _process = null;
  }

  Future<void> _stopMobile() async {
    try {
      await _recorder?.stop();
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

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
              strokeWidth: 2.5, color: colorScheme.primary),
        ),
      );
    }

    if (_isRecording) {
      return IconButton(
        onPressed: _handleTap,
        icon: Icon(Icons.stop_circle, color: colorScheme.error, size: 28),
        tooltip: context.l10n.stopRecording,
      );
    }

    return IconButton(
      onPressed: widget.disabled ? null : _handleTap,
      icon: const Icon(Icons.mic),
      tooltip: context.l10n.voiceInput,
    );
  }
}
