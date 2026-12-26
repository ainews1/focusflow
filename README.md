<div align="center">
  <img src="assets/images/logo.svg" alt="FocusFlow" width="100">
  <h1>FocusFlow</h1>
  <p><strong>Task management, Pomodoro timer, and AI agent chat — unified in one Flutter app.</strong></p>

  <a href="https://github.com/ainews1/focusflow/actions"><img src="https://github.com/ainews1/focusflow/workflows/CI/badge.svg" alt="CI"></a>
  <a href="https://github.com/ainews1/focusflow/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-7C3AED.svg" alt="License"></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.22+-02569B.svg?logo=flutter" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.3+-0175C2.svg?logo=dart" alt="Dart"></a>
  <a href="https://github.com/ainews1/focusflow/stargazers"><img src="https://img.shields.io/github/stars/ainews1/focusflow?style=social" alt="Stars"></a>

  <br><br>

  <img src="assets/images/banner.svg" alt="FocusFlow Banner" width="800">
</div>

---

## What is FocusFlow?

FocusFlow is an open-source productivity app built with Flutter that brings together **task management**, a **Pomodoro focus timer**, a **visual calendar**, and an **AI-powered assistant** — all in a single, beautiful interface.

Instead of switching between Todoist for tasks, a separate timer app, Google Calendar, and ChatGPT — FocusFlow gives you one unified workspace where everything is connected. Your AI agent can see your tasks, start focus sessions for you, and suggest how to organize your day.

**All your data stays on your device.** No accounts, no cloud sync, no subscriptions. Just you and your focus.

---

## Why FocusFlow?

- **Everything in one place** — Tasks, Pomodoro sessions, and calendar time-blocks work together seamlessly
- **AI agent that acts, not just talks** — Chat with an LLM that can create tasks, start timers, and schedule your day using function calling
- **Choose your AI** — Supports 6 providers: Claude, GPT-4, Gemini, Mistral, OpenRouter, or run locally with Ollama
- **Private & local-first** — All data stored on-device with SQLite. No account needed, no data leaves your phone
- **Production-grade architecture** — Clean Architecture, full test coverage, CI/CD pipeline
- **12 languages** — English, German, Spanish, French, Italian, Latvian, Lithuanian, Dutch, Norwegian, Russian, Sanskrit and Chinese, switchable in the app

---

## How to Use

### 1. Manage Your Tasks

Open the **Tasks** tab to create and organize your work. Each task supports:

- **Priority levels** — Low, Medium, High, or Critical (color-coded for quick scanning)
- **Status tracking** — Todo, In Progress, or Done
- **Subtasks** — Break big tasks into smaller steps
- **Tags** — Categorize with custom labels
- **Recurring rules** — Set tasks that repeat daily, weekly, or custom
- **Pomodoro estimates** — Plan how many focus sessions a task needs

Use the **search bar** to find tasks instantly, or **filter by status** to see only what matters right now.

### 2. Focus with Pomodoro Timer

Switch to the **Pomodoro** tab to start deep work sessions:

1. **Pick a task** to link your session to (optional)
2. **Hit start** — the circular timer counts down your work session
3. **Take breaks** — short breaks between sessions, long break after a set of 4
4. **Track your streaks** — see daily stats: sessions completed, total focus time, and your current streak

Customize everything in settings:
- Work duration: **5 – 60 minutes** (default: 25 min)
- Short break: **1 – 15 minutes** (default: 5 min)
- Long break: **5 – 30 minutes** (default: 15 min)
- Auto-start next work session or break

### 3. Plan Your Day with Calendar

The **Calendar** tab gives you three views:

- **Month view** — See which days have tasks and time-blocks at a glance
- **Week view** — Plan your week with a compact overview
- **Day view** — Hour-by-hour timeline from 6 AM to 11 PM

Create **time-blocks** to schedule focused work periods, meetings, or breaks. Each block can be linked to a task and color-coded. Drag blocks to reschedule on the fly.

### 4. Chat with Your AI Agent

The **Chat** tab connects you to an AI assistant that has direct access to your app's features:

> **You:** "I need to finish the quarterly report by Friday. Can you create a task and schedule two Pomodoro sessions for it tomorrow morning?"
>
> **AI:** Creates the task, sets priority to High, and suggests two 25-minute time-blocks at 9:00 AM and 9:30 AM.

**What the agent can do:**

| Command | Example |
|---------|---------|
| **Create tasks** | *"Add a task to review pull requests, high priority"* |
| **Update tasks** | *"Mark the design review as done"* |
| **Search tasks** | *"What tasks are in progress?"* |
| **Start Pomodoro** | *"Start a focus session for the API refactor"* |
| **Daily summary** | *"How productive was I today?"* |
| **Schedule planning** | *"Plan my Tuesday — I have 3 tasks due"* |

**Quick-action chips** appear below the chat for common prompts, so you can tap instead of type.

### 5. Configure Your AI Provider

Go to **Chat Settings** to set up your preferred LLM:

| Provider | Setup |
|----------|-------|
| **Anthropic (Claude)** | Paste your API key → pick Claude Opus, Sonnet, or Haiku |
| **OpenAI** | Paste your API key → pick GPT-4o, GPT-4.1, o3, or o3-mini |
| **Google (Gemini)** | Paste your API key → pick Gemini 2.5 Pro/Flash |
| **Mistral** | Paste your API key → pick Large, Medium, Small, or Codestral |
| **OpenRouter** | Single key for access to multiple models |
| **Ollama** | No key needed — runs locally on your machine |

API keys are stored with `flutter_secure_storage` (Keychain on iOS, EncryptedSharedPreferences on Android). **Keys never leave your device.**

---

## Quick Start

```bash
# Clone the repo
git clone https://github.com/ainews1/focusflow.git
cd focusflow

# Install dependencies & generate code
make setup

# Run on a connected device or emulator
flutter run
```

> **Prerequisites:** Flutter 3.22+ and Dart 3.3+. See the [Flutter install guide](https://docs.flutter.dev/get-started/install) if you don't have Flutter yet.

### Build for Release

```bash
make build-apk    # Android release APK → build/app/outputs/flutter-apk/
make build-ios    # iOS release (requires Xcode, no codesign)
```

### Development Commands

```bash
make codegen      # One-shot code generation (Freezed, Drift, Riverpod, etc.)
make watch        # Watch mode — regenerates on file changes
make analyze      # Static analysis + format check
make test         # Run tests with coverage
make clean        # Full clean (removes build artifacts & .dart_tool)
make all          # analyze → test → build-apk
```

---

## Architecture

FocusFlow follows **Clean Architecture** with strict layer separation per feature:

```
lib/
├── app/                  # Router, theme, DI configuration
├── core/                 # Database, error types, constants, extensions
├── features/
│   ├── task/             # Task management
│   ├── pomodoro/         # Pomodoro timer
│   ├── calendar/         # Calendar & time-blocks
│   └── agent_chat/       # AI agent with function calling
├── l10n/                 # Generated localizations (from assets/l10n)
├── shared/               # Cross-feature services & widgets
└── main.dart
```

Each feature contains:

```
feature/
├── domain/          # Entities, repository contracts, use cases
├── data/            # Datasources, DTOs, repository implementations
└── presentation/    # Pages, view models (Riverpod), states, widgets
```

### Tech Stack

| Layer | Technology |
|-------|-----------|
| **State** | Riverpod 3 (with code generation) |
| **Database** | Drift (SQLite) — typed DAOs, migrations |
| **Networking** | Dio + Retrofit |
| **DI** | GetIt + Injectable |
| **Routing** | GoRouter with shell navigation |
| **Error handling** | fpdart `Either` + sealed `Failure` types |
| **Code gen** | Freezed, JSON Serializable, Riverpod Generator |
| **UI** | Material 3, Google Fonts, flutter_animate |
| **Testing** | flutter_test, mockito, mocktail (80% coverage enforced) |
| **CI** | GitHub Actions — analyze, test, build Android & iOS |

---

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on setup, architecture rules, and the PR process.

## License

MIT &copy; [ainews1](https://github.com/ainews1)
