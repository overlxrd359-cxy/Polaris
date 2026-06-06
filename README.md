<p align="center">
  <br>
  <a href="README_CN.md">🇨🇳 中文</a>
  &nbsp;·&nbsp;
  <a href="LICENSE">📄 MIT License</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://img.shields.io/badge/Polaris-v0.0.2-8B5CF6?style=for-the-badge&logo=star&logoColor=white">
    <img src="https://img.shields.io/badge/Polaris-v0.0.2-6C5CE7?style=for-the-badge&logo=star&logoColor=white" alt="Polaris v0.0.2">
  </picture>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14.0+-blue?logo=apple" alt="macOS 14.0+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange?logo=swift" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/SwiftUI-Native-purple?logo=swift" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Core%20Data-Persistent-green" alt="Core Data">
  <img src="https://img.shields.io/badge/License-MIT-lightgrey" alt="MIT License">
</p>

<h1 align="center">
  <img src="https://raw.githubusercontent.com/twitter/twemoji/master/assets/svg/2b50.svg" width="28" alt="star">
  Polaris
  <img src="https://raw.githubusercontent.com/twitter/twemoji/master/assets/svg/2b50.svg" width="28" alt="star">
</h1>

<p align="center"><em>Navigate your journey. Plan smart. Execute better.</em></p>

<p align="center">
  <strong>An AI-powered study &amp; work planning companion for macOS</strong>
</p>

<br>

---

## ✨ What is Polaris?

**Polaris** is a beautiful, native macOS application that helps students and professionals plan their learning or work journey. Named after the North Star that guides travelers, Polaris keeps you on course toward your goals.

Drop in your study or work plan — in any format — and let **AI** automatically structure it into organized phases with timelines. Track your daily progress, get AI-powered feedback, and watch your plan advance in real time.

---

## 🎯 Key Features

<table>
<tr>
<td width="50%">

### 🧠 AI-Powered Planning
- Paste **free-form text** — AI extracts phases, tasks, and timelines
- Supports **OpenAI · Gemini · DeepSeek** (bring your own API key)
- **Streaming chat** with plan-aware context

### 📊 Smart Progress Tracking
- **Per-phase** granular progress (not just done/not-done)
- **AI auto-advance**: analyzes daily logs and updates progress automatically
- **Weighted progress** calculation by phase duration

</td>
<td width="50%">

### 🎨 Premium Design
- **Glass morphism** with flowing RGB accents
- **Dark & Light** mode with aurora/meteor effects
- **Mouse trail** particles and custom glow cursor
- **English · 中文** bilingual support

### 🔒 Secure & Personal
- **macOS Keychain** encrypted password storage
- **Multi-account** support with easy switching
- **Auto-login** — remember me

</td>
</tr>
</table>

---

## 🏗 Architecture

```
Polaris/
├── PlanerApp.swift              ← @main entry + Core Data injection
├── AppDelegate.swift            ← Window styling (titlebar, theme)
│
├── Core/
│   ├── DataModel/               ← Core Data schema (4 entities)
│   │   ├── PolarisDataModel.xcdatamodeld
│   │   └── PersistenceController.swift
│   └── Extensions/
│       ├── Color+Theme.swift    ← Adaptive dark/light palette
│       ├── View+Glass.swift     ← Glass morphism modifier
│       └── View+Glow.swift      ← RGB glow / flowing border effects
│
├── Models/
│   ├── PlanEntity+Extensions    ← Progress calculation (weighted avg)
│   ├── PlanPhase+Extensions     ← Per-phase granular progress
│   ├── DailyLog+Extensions      ← Daily log helpers
│   └── AIConfig.swift           ← AI provider config (UserDefaults)
│
├── Services/
│   ├── AIService/
│   │   ├── AIServiceProtocol    ← Protocol + ParsedPlan model + Factory
│   │   ├── OpenAIProvider       ← GPT-4o streaming API
│   │   ├── GeminiProvider       ← Gemini 2.0 Flash SSE streaming
│   │   └── DeepSeekProvider     ← OpenAI-compatible
│   ├── AuthManager.swift        ← Login / Register / Keychain
│   ├── ThemeManager.swift       ← Dark/Light + Locale + Aurora toggle
│   └── PlanParserService.swift  ← Text preprocessing
│
├── ViewModels/
│   ├── PlanInputViewModel       ← AI parsing state machine
│   └── AIChatViewModel          ← Streaming chat + quick actions
│
├── Views/
│   ├── Main/
│   │   ├── ContentView          ← Root navigation (SplitView)
│   │   ├── SidebarView          ← Plan list + progress rings
│   │   └── WelcomeView          ← Animated landing
│   ├── Plan/
│   │   ├── PlanInputView        ← Text input + AI trigger
│   │   ├── PlanDetailView       ← Full detail (timeline + phases + log)
│   │   ├── PlanPhaseCard        ← Phase card (timeline dot + progress bar)
│   │   ├── PlanTimelineView     ← Gantt-like horizontal timeline
│   │   └── DailyLogView         ← Daily task logger
│   ├── AI/
│   │   ├── AIAnalysisView       ← Parsed result display
│   │   ├── AIChatView           ← Full chat interface
│   │   └── AIChatBubble         ← Message bubble (Markdown)
│   ├── Auth/
│   │   ├── AuroraLoginView      ← Aurora + meteor login screen
│   │   └── AccountMenuView      ← Account switcher / password / logout
│   ├── Settings/
│   │   └── SettingsView         ← API keys + Theme + Language
│   └── Components/
│       ├── TechBackground       ← Grid + particles + aurora
│       ├── GlassCard            ← Reusable glass card
│       ├── GlowButton           ← Hover-glow button
│       ├── ProgressRing         ← Animated gradient ring
│       ├── NeonDivider          ← Glowing divider
│       ├── GlowCursor           ← Custom RGB cursor (AppKit)
│       └── MouseTrailView       ← Cursor particle trail
│
└── Utilities/
    ├── HapticManager            ← NSHapticFeedback wrapper
    └── KeychainHelper           ← Secure password storage
```

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| **UI** | SwiftUI (native) |
| **AppKit Bridge** | NSViewRepresentable (cursor, window) |
| **Data** | Core Data (4 entities, cascade delete) |
| **AI** | URLSession + SSE streaming |
| **Security** | macOS Keychain (Security framework) |
| **Haptics** | NSHapticFeedbackManager |
| **Minimum OS** | macOS 14 Sonoma+ |

---

## 🚀 Quick Start

### Prerequisites
- macOS 14 (Sonoma) or later
- Xcode 15.2+
- An API key from one of: [OpenAI](https://platform.openai.com) · [Google AI](https://aistudio.google.com) · [DeepSeek](https://platform.deepseek.com)

### Build & Run

```bash
# Clone
git clone https://github.com/your-username/Polaris.git
cd Polaris

# Open in Xcode
open Polaris.xcodeproj

# Build & Run (Cmd+R)
```

### First Launch
1. 🔑 **Create account** on the aurora login screen
2. ☑️ Check **"Remember me"** for auto-login
3. ⚙️ Go to **Settings** → add your AI provider API key
4. ➕ Click **＋** → paste your plan → **Parse with AI**
5. 📝 Log daily tasks → watch progress advance

---

## 📸 Screenshots

> *Coming soon — build and run to see the design!*

---

## 🗺 Roadmap

- [x] AI plan parsing (OpenAI / Gemini / DeepSeek)
- [x] Streaming AI chat
- [x] Granular per-phase progress
- [x] AI auto-advance progress
- [x] User authentication (Keychain)
- [x] Dark / Light mode
- [x] Aurora & meteor effects
- [x] Bilingual (EN / 中文)
- [ ] iCloud sync
- [ ] Calendar integration
- [ ] Widgets
- [ ] iOS companion app

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  <sub>Made with ❤️ for planners, learners, and dreamers.</sub>
  <br><br>
  <sub>⭐ Star this repo if you find it useful!</sub>
</p>
