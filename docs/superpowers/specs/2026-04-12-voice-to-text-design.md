# Voice-to-Text for Chat Agent

**Date:** 2026-04-12
**Status:** Approved
**Feature:** Voice input in the AI agent chat using OpenAI Whisper API

---

## Summary

Add a microphone button to the chat input bar that records audio and transcribes it to text via OpenAI's Whisper API. The transcribed text is inserted into the text field for the user to review and edit before sending. This is a pure input mechanism — the existing `sendMessage(String)` pipeline handles everything downstream.

## Interaction Design

- **Tap-to-toggle:** Tap the mic button to start recording, tap again to stop
- **Text goes into the input field** — user can edit before sending
- **Button placement:** Right side, between TextField and Send button: `[TextField] [Mic] [Send]`
- **Visual feedback:** Minimal — mic icon turns red with pulse animation while recording, loading spinner during transcription

## Architecture

### New Files

```
lib/features/agent_chat/
├── data/
│   └── datasources/
│       └── whisper_service.dart        # Dio multipart upload to Whisper API
└── presentation/
    └── widgets/
        └── voice_input_button.dart     # Mic button with record/stop/loading states
```

### Dependencies

- `record: ^5.1.0` — cross-platform audio recording (iOS, Android, Linux, Web)
- `path_provider` — already present in pubspec.yaml

### No Changes Required

- Domain layer — no new entities, repos, or use cases
- Chat viewmodel — still receives `sendMessage(String)`
- Chat repository — unchanged
- LLM providers — unchanged
- Database schema — unchanged

## Data Flow

```
1. User taps mic button
2. Check microphone permission (request if first time)
3. record package captures audio → temp .m4a file (AAC-LC codec)
4. User taps mic button again → recording stops
5. WhisperService uploads file to OpenAI POST /v1/audio/transcriptions
   - model: "whisper-1"
   - file: recorded .m4a
   - language: current app locale ISO code (hint for accuracy)
6. Response text inserted into TextEditingController
7. User reviews/edits text, taps Send
8. Existing sendMessage(String) pipeline handles the rest
9. Temp .m4a file deleted
```

## WhisperService

```dart
class WhisperService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  Future<String> transcribe(String filePath, {String? language}) async {
    final apiKey = await _secureStorage.read(key: 'openai_api_key');
    // Throws WhisperTranscriptionFailure if no key
    // POST multipart/form-data to https://api.openai.com/v1/audio/transcriptions
    // model: "whisper-1", file: .m4a, language: optional ISO code
    // Returns transcribed text string
  }
}
```

- Reuses existing OpenAI API key from `flutter_secure_storage`
- Registered as singleton in GetIt/Injectable
- Passes app locale as language hint for multilingual accuracy (17 languages)
- Throws `WhisperTranscriptionFailure` (new variant of existing `Failure` sealed type)

## VoiceInputButton Widget

### States

| State | Icon | Appearance | Behavior |
|-------|------|------------|----------|
| **Idle** | `Icons.mic` | Default surface color | Tap → start recording |
| **Recording** | `Icons.mic` | Red tint, pulse animation via `flutter_animate` | Tap → stop recording |
| **Transcribing** | `CircularProgressIndicator` | Small loading spinner | Non-interactive |

### Recording Flow

1. Tap → check/request microphone permission
2. Start recording: `AudioEncoder.aacLc`, output to temp directory `.m4a` file
3. Icon turns red with pulse animation
4. Tap again → stop recording
5. Show loading spinner
6. Call `WhisperService.transcribe(filePath)`
7. Success → append text to `TextEditingController`, return to idle
8. Error → show `SnackBar` with error message, return to idle

### Input Bar Layout

```
Row(
  children: [
    Expanded(child: TextField(...)),
    SizedBox(width: 4),
    VoiceInputButton(onTextReceived: (text) => controller.text += text),
    SizedBox(width: 4),
    IconButton.filled(icon: Icon(Icons.send), onPressed: onSend),
  ],
)
```

## Error Handling

| Scenario | Behavior |
|----------|----------|
| No OpenAI API key | SnackBar: "Add your OpenAI API key in Chat Settings to use voice input" |
| Mic permission denied | SnackBar: "Microphone permission required for voice input" |
| Recording too short (<0.5s) | Discard silently, return to idle |
| Network error | SnackBar: "Transcription failed. Check your connection." |
| Whisper returns empty text | SnackBar: "No speech detected. Try again." |
| User taps Send while transcribing | Sends current text field content; transcription appends when done |
| User navigates away while recording | Stop recording, discard temp file in `dispose()` |

## Platform Permissions

- **Android:** `<uses-permission android:name="android.permission.RECORD_AUDIO"/>` in `AndroidManifest.xml`
- **iOS:** `NSMicrophoneUsageDescription` in `Info.plist` with user-facing explanation

## Testing Strategy

- Unit test `WhisperService` with mocked Dio (verify multipart request format, error handling)
- Widget test `VoiceInputButton` state transitions (idle → recording → transcribing → idle)
- Widget test error states (no API key, permission denied)
- Integration test: verify transcribed text appears in text field
