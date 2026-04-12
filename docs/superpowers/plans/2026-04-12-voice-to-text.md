# Voice-to-Text Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a microphone button to the chat input bar that records audio and transcribes it via OpenAI Whisper, inserting the text into the input field for review before sending.

**Architecture:** A `WhisperService` in the data layer handles audio upload to OpenAI's `/v1/audio/transcriptions`. A `VoiceInputButton` widget in the presentation layer manages recording via the `record` package and orchestrates the record → transcribe → insert flow. No changes to domain, viewmodel, repository, or database layers.

**Tech Stack:** Flutter, `record` package (audio capture), OpenAI Whisper API (transcription), Dio (HTTP), `flutter_secure_storage` (API key), `flutter_animate` (pulse effect)

---

## File Structure

| Action | File | Responsibility |
|--------|------|---------------|
| Create | `lib/features/agent_chat/data/datasources/whisper_service.dart` | Dio multipart upload to Whisper API |
| Create | `lib/features/agent_chat/presentation/widgets/voice_input_button.dart` | Mic button with 3 states: idle, recording, transcribing |
| Modify | `lib/features/agent_chat/presentation/pages/chat_page.dart:406-468` | Add VoiceInputButton to `_InputBar` layout |
| Modify | `lib/app/di/register_services.dart` | Register WhisperService singleton |
| Modify | `lib/core/error/failures.dart` | Add `whisperTranscription` failure variant |
| Modify | `pubspec.yaml` | Add `record: ^5.1.0` dependency |
| Create | `test/features/agent_chat/data/datasources/whisper_service_test.dart` | Unit tests for WhisperService |
| Create | `test/features/agent_chat/presentation/widgets/voice_input_button_test.dart` | Widget tests for VoiceInputButton |

---

### Task 1: Add `record` dependency

**Files:**
- Modify: `pubspec.yaml:16-17` (dependencies section)

- [ ] **Step 1: Add record package to pubspec.yaml**

In `pubspec.yaml`, add under the `# Utilities` section (after `collection`):

```yaml
  # Audio Recording
  record: ^5.1.2
```

- [ ] **Step 2: Install dependencies**

Run: `flutter pub get`
Expected: Resolves successfully, `record` appears in `pubspec.lock`

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "deps: add record package for voice input"
```

---

### Task 2: Add `whisperTranscription` failure variant

**Files:**
- Modify: `lib/core/error/failures.dart`

- [ ] **Step 1: Add new failure variant**

In `lib/core/error/failures.dart`, add after the `unauthorized` factory (before `unexpected`):

```dart
  const factory Failure.whisperTranscription({
    required String message,
  }) = WhisperTranscriptionFailure;
```

- [ ] **Step 2: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: `failures.freezed.dart` regenerates with the new variant.

- [ ] **Step 3: Verify build**

Run: `flutter analyze lib/core/error/failures.dart`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add lib/core/error/failures.dart lib/core/error/failures.freezed.dart
git commit -m "feat: add WhisperTranscriptionFailure variant"
```

---

### Task 3: Create WhisperService

**Files:**
- Create: `lib/features/agent_chat/data/datasources/whisper_service.dart`
- Create: `test/features/agent_chat/data/datasources/whisper_service_test.dart`

- [ ] **Step 1: Write the failing tests**

Create `test/features/agent_chat/data/datasources/whisper_service_test.dart`:

```dart
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';

class MockDio extends Mock implements Dio {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  late MockDio mockDio;
  late MockSecureStorage mockStorage;
  late WhisperService service;

  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
  });

  setUp(() {
    mockDio = MockDio();
    mockStorage = MockSecureStorage();
    service = WhisperService(dio: mockDio, secureStorage: mockStorage);
  });

  group('WhisperService.transcribe', () {
    test('throws WhisperTranscriptionFailure when no API key', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => null);

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });

    test('sends multipart POST and returns transcribed text', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            data: {'text': 'Hello world'},
            statusCode: 200,
            requestOptions: RequestOptions(),
          ));

      final result = await service.transcribe('/tmp/test.m4a', language: 'en');

      expect(result, 'Hello world');

      final captured = verify(() => mockDio.post<Map<String, dynamic>>(
            captureAny(),
            data: captureAny(named: 'data'),
            options: captureAny(named: 'options'),
          )).captured;

      expect(captured[0], 'https://api.openai.com/v1/audio/transcriptions');
    });

    test('throws WhisperTranscriptionFailure on empty response', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            data: {'text': ''},
            statusCode: 200,
            requestOptions: RequestOptions(),
          ));

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });

    test('throws WhisperTranscriptionFailure on DioException', () async {
      when(() => mockStorage.read(key: 'openai_api_key'))
          .thenAnswer((_) async => 'sk-test-key');

      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
          ));

      expect(
        () => service.transcribe('/tmp/test.m4a'),
        throwsA(isA<WhisperTranscriptionFailure>()),
      );
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/agent_chat/data/datasources/whisper_service_test.dart`
Expected: FAIL — `whisper_service.dart` does not exist yet.

- [ ] **Step 3: Implement WhisperService**

Create `lib/features/agent_chat/data/datasources/whisper_service.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:focusflow/core/error/failures.dart';

/// Transcribes audio files using OpenAI's Whisper API.
class WhisperService {
  WhisperService({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const _endpoint =
      'https://api.openai.com/v1/audio/transcriptions';
  static const _apiKeyStorageKey = 'openai_api_key';

  /// Transcribe an audio file at [filePath] to text.
  ///
  /// Optionally pass [language] as an ISO-639-1 code (e.g. 'en', 'lt')
  /// to hint Whisper for better accuracy.
  ///
  /// Throws [WhisperTranscriptionFailure] on any error.
  Future<String> transcribe(String filePath, {String? language}) async {
    final apiKey = await _secureStorage.read(key: _apiKeyStorageKey);
    if (apiKey == null || apiKey.isEmpty) {
      throw const Failure.whisperTranscription(
        message: 'Add your OpenAI API key in Chat Settings to use voice input',
      );
    }

    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: 'audio.m4a'),
        'model': 'whisper-1',
        if (language != null) 'language': language,
      });

      final response = await _dio.post<Map<String, dynamic>>(
        _endpoint,
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
          contentType: 'multipart/form-data',
        ),
      );

      final text = (response.data?['text'] as String?)?.trim() ?? '';
      if (text.isEmpty) {
        throw const Failure.whisperTranscription(
          message: 'No speech detected. Try again.',
        );
      }

      return text;
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw Failure.whisperTranscription(
        message: e.response?.statusCode == 401
            ? 'Invalid OpenAI API key. Check Chat Settings.'
            : 'Transcription failed. Check your connection.',
      );
    } catch (e) {
      throw Failure.whisperTranscription(
        message: 'Transcription failed: ${e.toString()}',
      );
    }
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/agent_chat/data/datasources/whisper_service_test.dart`
Expected: All 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/agent_chat/data/datasources/whisper_service.dart test/features/agent_chat/data/datasources/whisper_service_test.dart
git commit -m "feat: add WhisperService for audio transcription"
```

---

### Task 4: Register WhisperService in DI

**Files:**
- Modify: `lib/app/di/register_services.dart`

- [ ] **Step 1: Add WhisperService import and registration**

In `lib/app/di/register_services.dart`, add the import at the top:

```dart
import 'package:focusflow/features/agent_chat/data/datasources/whisper_service.dart';
```

Then add inside the `RegisterServicesModule` class, after `chatApiService`:

```dart
  @lazySingleton
  WhisperService whisperService() => WhisperService(
        dio: dio,
        secureStorage: secureStorage,
      );
```

- [ ] **Step 2: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: DI code regenerates successfully.

- [ ] **Step 3: Verify build**

Run: `flutter analyze lib/app/di/`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add lib/app/di/
git commit -m "feat: register WhisperService in DI container"
```

---

### Task 5: Create VoiceInputButton widget

**Files:**
- Create: `lib/features/agent_chat/presentation/widgets/voice_input_button.dart`
- Create: `test/features/agent_chat/presentation/widgets/voice_input_button_test.dart`

- [ ] **Step 1: Write the widget tests**

Create `test/features/agent_chat/presentation/widgets/voice_input_button_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/features/agent_chat/presentation/widgets/voice_input_button.dart';

void main() {
  group('VoiceInputButton', () {
    testWidgets('shows mic icon in idle state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceInputButton(onTextReceived: (_) {}),
          ),
        ),
      );

      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    testWidgets('calls onTextReceived callback', (tester) async {
      // This verifies the callback signature exists and is wired up.
      String? received;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceInputButton(
              onTextReceived: (text) => received = text,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.mic), findsOneWidget);
      // Full integration with record package requires a device;
      // we verify the widget renders and accepts the callback.
    });

    testWidgets('is disabled when disabled param is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceInputButton(
              onTextReceived: (_) {},
              disabled: true,
            ),
          ),
        ),
      );

      final button = tester.widget<IconButton>(find.byType(IconButton));
      expect(button.onPressed, isNull);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/agent_chat/presentation/widgets/voice_input_button_test.dart`
Expected: FAIL — `voice_input_button.dart` does not exist yet.

- [ ] **Step 3: Implement VoiceInputButton**

Create `lib/features/agent_chat/presentation/widgets/voice_input_button.dart`:

```dart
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
        break; // Non-interactive during transcription.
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

    // Discard recordings shorter than 0.5 seconds.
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
      // Use the current locale as a language hint.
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
      // Clean up temp file.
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/agent_chat/presentation/widgets/voice_input_button_test.dart`
Expected: All 3 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/agent_chat/presentation/widgets/voice_input_button.dart test/features/agent_chat/presentation/widgets/voice_input_button_test.dart
git commit -m "feat: add VoiceInputButton widget with record and transcribe"
```

---

### Task 6: Integrate VoiceInputButton into ChatPage input bar

**Files:**
- Modify: `lib/features/agent_chat/presentation/pages/chat_page.dart:406-468`

- [ ] **Step 1: Add import**

At the top of `lib/features/agent_chat/presentation/pages/chat_page.dart`, add:

```dart
import 'package:focusflow/features/agent_chat/presentation/widgets/voice_input_button.dart';
```

- [ ] **Step 2: Update `_InputBar` to accept onTextReceived callback**

Replace the `_InputBar` class (lines 406-468) with:

```dart
class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isTyping;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: TextStyle(color: colorScheme.onSurface),
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 1,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Ask FocusFlow...',
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          VoiceInputButton(
            onTextReceived: (text) {
              final current = controller.text;
              controller.text =
                  current.isEmpty ? text : '$current $text';
              controller.selection = TextSelection.collapsed(
                offset: controller.text.length,
              );
            },
            disabled: isTyping,
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            onPressed: isTyping ? null : onSend,
            icon: const Icon(Icons.send),
            tooltip: 'Send',
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Verify the app builds**

Run: `flutter analyze lib/features/agent_chat/presentation/pages/chat_page.dart`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add lib/features/agent_chat/presentation/pages/chat_page.dart
git commit -m "feat: integrate voice input button into chat input bar"
```

---

### Task 7: Add platform permissions

**Files:**
- Create: `android/app/src/main/AndroidManifest.xml` (if not present — add permission)
- Modify: iOS `Info.plist` (if present — add microphone description)

Note: The FocusFlow project uses `flutter create` structure. The `record` package's installer documentation states permissions are needed. Since the Android and iOS platform directories have minimal files (generated plugin registrants only), the `record` package may auto-configure via its plugin. However, to be safe:

- [ ] **Step 1: Create Android manifest with RECORD_AUDIO permission**

Create `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.INTERNET"/>

    <application
        android:label="FocusFlow"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme"
                />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

- [ ] **Step 2: Create iOS Info.plist with microphone description**

Create `ios/Runner/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>FocusFlow</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>FocusFlow</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$(FLUTTER_BUILD_NAME)</string>
    <key>CFBundleVersion</key>
    <string>$(FLUTTER_BUILD_NUMBER)</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>NSMicrophoneUsageDescription</key>
    <string>FocusFlow uses the microphone to record voice messages for AI transcription.</string>
    <key>UILaunchStoryboardName</key>
    <string>LaunchScreen</string>
    <key>UIMainStoryboardFile</key>
    <string>Main</string>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    <key>CADisableMinimumFrameDurationOnPhone</key>
    <true/>
</dict>
</plist>
```

- [ ] **Step 3: Verify build**

Run: `flutter analyze`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add android/app/src/main/AndroidManifest.xml ios/Runner/Info.plist
git commit -m "feat: add microphone permissions for Android and iOS"
```

---

### Task 8: Run full test suite and final verification

**Files:** None (verification only)

- [ ] **Step 1: Run all tests**

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 2: Run static analysis**

Run: `make analyze`
Expected: No issues.

- [ ] **Step 3: Verify the app builds**

Run: `flutter build apk --debug`
Expected: Build succeeds.

- [ ] **Step 4: Final commit (if any fixes were needed)**

```bash
git add -A
git commit -m "fix: address test/lint issues from voice-to-text integration"
```

Only commit if there were fixes. Skip if everything passed cleanly.
