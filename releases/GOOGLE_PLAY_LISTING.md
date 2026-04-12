# Google Play Store Listing — FocusFlow

## App Details

**Package name:** `com.focusflow.app`
**Default language:** English (US)
**Category:** Productivity
**Content rating:** Everyone

---

## Store Listing

### App name (30 chars max)
FocusFlow - AI Focus Timer

### Short description (80 chars max)
Tasks, Pomodoro timer & AI assistant in one app. Stay focused, get things done.

### Full description (4000 chars max)
FocusFlow is your all-in-one productivity companion that combines task management, a Pomodoro focus timer, a visual calendar, and an AI-powered assistant — all in a single, beautifully designed app.

Stop switching between Todoist, a timer app, Google Calendar, and ChatGPT. FocusFlow brings everything together so your workflow stays seamless.

KEY FEATURES

📋 SMART TASK MANAGEMENT
• Create tasks with priorities (Low, Medium, High, Critical)
• Track status: Todo, In Progress, Done
• Add subtasks, tags, and recurring rules
• Estimate Pomodoro sessions per task
• Search and filter instantly

⏱️ POMODORO FOCUS TIMER
• Beautiful circular countdown timer
• Customizable work sessions (5-60 minutes)
• Short and long break timers
• Auto-start next session option
• Daily stats: sessions completed, focus time, streaks

📅 VISUAL CALENDAR
• Month, week, and day views
• Hour-by-hour timeline (6 AM - 11 PM)
• Drag-and-drop time blocks
• Link time blocks to tasks
• Color-coded scheduling

🤖 AI ASSISTANT WITH REAL ACTIONS
Chat with an AI that actually controls your app:
• "Create a task to review the budget" → creates the task
• "What's on my schedule today?" → shows your tasks
• "Start a focus session" → starts Pomodoro timer
• "Plan my afternoon" → suggests time blocks

Choose from multiple AI providers:
• Groq (Free!) — Llama 3.3 70B, Mixtral
• Anthropic — Claude Opus, Sonnet, Haiku
• OpenAI — GPT-4o, GPT-4.1
• Google — Gemini 2.5 Pro/Flash
• Mistral — Large, Medium, Codestral
• Ollama — Run AI locally on your device

🎤 VOICE INPUT
Tap the mic button to speak your commands. Uses Groq's free Whisper transcription for accurate voice-to-text in 17 languages.

🔒 PRIVATE & LOCAL
All your data stays on your device. No account required. No cloud sync. No subscriptions. API keys stored securely and never leave your phone.

🌍 17 LANGUAGES
Fully localized from day one.

FocusFlow is open source and built with love using Flutter.

### Tags/Keywords
productivity, pomodoro, timer, task management, focus, AI assistant, calendar, time blocking, to-do list, schedule planner

---

## Graphics Needed

Upload these in Google Play Console:

| Asset | Size | Notes |
|-------|------|-------|
| App icon | 512x512 PNG | Use the logo from assets/images/logo.svg |
| Feature graphic | 1024x500 PNG | Use the banner from assets/images/banner.svg |
| Phone screenshots | 2-8 screenshots | Take from a running device (1080x1920 or similar) |

### How to take screenshots:
1. Install APK on an Android phone or emulator
2. Open each tab (Tasks, Pomodoro, Calendar, Chat)
3. Take screenshots with: `adb exec-out screencap -p > screenshot.png`

---

## Publishing Steps

1. **Create a Google Play Developer account**
   - Go to: https://play.google.com/console
   - One-time fee: $25
   - Sign in with your Google account

2. **Create a new app**
   - Click "Create app"
   - Name: FocusFlow
   - Default language: English
   - App or Game: App
   - Free or Paid: Free

3. **Fill out the store listing**
   - Copy the text above into the appropriate fields
   - Upload the app icon, feature graphic, and screenshots

4. **Content rating**
   - Fill out the content rating questionnaire
   - Select "Everyone" (no objectionable content)

5. **App content**
   - Privacy policy: Add a link (you can use a GitHub page)
   - Data safety: App stores data locally only, no data collection
   - Ads: No ads
   - Target audience: General

6. **Upload the AAB**
   - Go to: Release > Production > Create new release
   - Upload: `releases/focusflow-release.aab`
   - Release name: 1.0.0
   - Release notes: "Initial release of FocusFlow — tasks, Pomodoro timer, calendar, and AI assistant."

7. **Review and publish**
   - Google reviews take 1-7 days for new apps
   - You'll get an email when approved

---

## Privacy Policy (minimal)

Host this on GitHub Pages or as a gist:

```
FocusFlow Privacy Policy

Last updated: 2026-04-12

FocusFlow stores all data locally on your device. We do not collect,
transmit, or store any personal information on external servers.

API keys you configure (for AI providers like Groq, OpenAI, etc.) are
stored in your device's secure storage and are only sent directly to
the respective API provider when you use the AI chat or voice features.

No analytics, no tracking, no ads.

Contact: [your email]
```
