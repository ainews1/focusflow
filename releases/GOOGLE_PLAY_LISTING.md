# Google Play listing: FocusFlow

**App ID:** `app.focusflow` (permanent after the first upload)
**Category:** Productivity
**Privacy policy:** https://github.com/ainews1/focusflow/blob/main/PRIVACY.md

## App name

FocusFlow: Tasks & Focus Timer

## Short description

Tasks, Pomodoro timer, calendar and goals in one app, with an AI assistant.

## Full description

FocusFlow puts your tasks, focus timer, calendar and goals in one calm app.

TASKS
• Set priorities, due dates, times and tags
• Break work into subtasks
• Estimate how many focus sessions a task needs
• Type into quick add to capture a task from most screens

FOCUS TIMER
• Work in focus sessions of 5 to 60 minutes
• Take short and long breaks
• Get an alert when time is up, even with the app closed
• See your sessions, focus time and streak

CALENDAR
• Switch between month, week and day views
• Drag time blocks to move them

GOALS
• Split a goal into steps and see them on an interactive map
• Watch progress grow as you finish each step

AI ASSISTANT (OPTIONAL)
Ask it to plan your day, break down a goal, create tasks or start the timer. You can type or speak.
The assistant needs your own API key from Anthropic, OpenAI, Google, Mistral, OpenRouter or Groq. Voice input needs a Groq key. Providers may charge for use. AI answers can be wrong, so check anything important.

PRIVACY
• No account, ads or analytics
• Your tasks and goals are stored on your device
• If you use the AI features, your messages, recordings and the related tasks are sent to the provider you choose
• You can report an AI reply to the developer from the chat

12 LANGUAGES
English, Chinese, Dutch, French, German, Italian, Latvian, Lithuanian, Norwegian, Russian, Sanskrit and Spanish.

FocusFlow is open source.

## Play Console answers

- **Ads:** none.
- **App access:** everything works without a login. The AI assistant needs an API
  key, so give reviewers a temporary one with a low spending limit.
- **Exact alarms:** yes. FocusFlow is a timer app and must alert on time.
- **Data safety:** do not answer "no data leaves the device". The optional AI
  features send messages, voice recordings and task content to the AI provider,
  and a report sends the reply and a note to the developer. All of it is
  optional and encrypted in transit.
- **Content rating:** answer the questionnaire and mention the AI chat.
- **AI-generated content:** replies can be reported in the app with the flag
  button under each reply.

## Building the upload

    flutter build appbundle --release --dart-define=REPORT_URL=https://...

Gradle 8.14 needs JDK 17 to 24. If Flutter picks a newer one, run
`flutter config --jdk-dir=<path>` first.

`REPORT_URL` is the form that receives reports. Without it the report button is
hidden, which breaks Google Play's AI-generated content policy. Raise the number
after `+` in `version:` in `pubspec.yaml` before every new upload.
