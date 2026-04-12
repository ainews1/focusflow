import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum _VoiceState { idle, listening }

/// A microphone button that uses on-device speech recognition.
///
/// Tap to start listening, tap again to stop. Recognized text is delivered
/// via [onTextReceived] as the user speaks (real-time partial results).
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
  final SpeechToText _speech = SpeechToText();
  _VoiceState _state = _VoiceState.idle;
  bool _initialized = false;

  @override
  void dispose() {
    if (_state == _VoiceState.listening) {
      _speech.stop();
    }
    super.dispose();
  }

  Future<void> _onTap() async {
    switch (_state) {
      case _VoiceState.idle:
        await _startListening();
      case _VoiceState.listening:
        await _stopListening();
    }
  }

  Future<void> _startListening() async {
    if (!_initialized) {
      _initialized = await _speech.initialize(
        onError: (error) {
          if (mounted) {
            setState(() => _state = _VoiceState.idle);
            if (error.permanent) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Speech recognition not available on this device'),
                ),
              );
            }
          }
        },
      );
    }

    if (!_initialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission required for voice input'),
          ),
        );
      }
      return;
    }

    final locale = Localizations.localeOf(context).languageCode;

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          widget.onTextReceived(result.recognizedWords);
          if (mounted) {
            setState(() => _state = _VoiceState.idle);
          }
        }
      },
      localeId: locale,
      listenMode: ListenMode.dictation,
    );

    if (mounted) {
      setState(() => _state = _VoiceState.listening);
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) {
      setState(() => _state = _VoiceState.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (_state) {
      _VoiceState.listening => IconButton(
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
          tooltip: 'Stop listening',
        ),
      _VoiceState.idle => IconButton(
          onPressed: widget.disabled ? null : _onTap,
          icon: const Icon(Icons.mic),
          tooltip: 'Voice input',
        ),
    };
  }
}
