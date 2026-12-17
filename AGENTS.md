# AGENTS.md — ҮН КОШ (MBANK Kyrgyz Voice AI Platform)

## 1. Project Overview

"ҮН КОШ" is a gamified Kyrgyz speech dataset collection mobile application designed as a native extension of the MBANK ecosystem. It collects high-quality Kyrgyz Speech-to-Text (STT) and Text-to-Speech (TTS) audio datasets from MBANK employees (Phase 1) and public users (Phase 2).

## 2. Tech Stack & Architecture

- **Framework:** Flutter (Dart) targeting iOS, Android, and WebView integration.
- **Audio Recording:** `record` package configured strictly for `AudioEncoder.wav`, `16000 Hz` sample rate, `1` channel (Mono).
- **Audio Playback:** `just_audio` package with `path_provider` for local temporary storage.
- **Folder Structure:**
  - `lib/theme/` — MBANK brand colors, typography, and theme definitions.
  - `lib/models/` — Data models (`PromptItem`, `RecordingItem`, `UserStats`).
  - `lib/data/` — Pre-loaded Kyrgyz banking & daily STT/TTS prompt datasets.
  - `lib/screens/` — Main screens (`welcome_screen`, `main_shell_screen`, `home_screen`, `tasks_screen`, `recording_screen`, `preview_screen`, `leaderboard_screen`, `rewards_screen`, `my_recordings_screen`, `profile_screen`).
  - `lib/widgets/` — Reusable UI cards, waveform visualizers, and status badges.
  - `lib/services/` — Isolated API and audio service layer (ready for FastAPI backend).

## 3. Strict Brand & UI Rules (MBANK Identity)

- **Preserve Existing Theme:** Always use the established MBANK color palette, card border radiuses, and shadows defined in `lib/theme/app_theme.dart`. Never introduce generic Material blue/green colors.
- **Language & Typography:** All user-facing UI text, labels, error messages, and sample prompts MUST be in natural, grammatically correct Kyrgyz using proper Cyrillic characters (`Ө, Ү, Ң`).
- **Verification Rule:** Never credit points as "approved" immediately upon upload. Newly submitted recordings must always enter the `"Текшерилүүдө"` (Pending) state and increment pending points only.

## 4. Coding & Safety Standards

- Keep UI components modular; avoid putting business logic or audio stream controllers directly inside large screen build methods.
- Always check microphone permissions gracefully before starting a recording session.
- Do not modify files inside `stitch_design/` (keep it as a read-only visual reference).
- Run `flutter analyze` only when explicitly requested or after major multi-file refactors.

## 5. Token & Credit Optimization Rules (Strict Efficiency)

- **Targeted File Reading Only:** Never scan or list the entire project tree, `stitch_design/`, `ios/`, `android/`, `build/`, or `.dart_tool/` unless specifically instructed. Read only the exact files mentioned in the prompt or directly imported by the target file.
- **Surgical Diffs Over Full Rewrites:** Apply targeted edits/diffs to existing functions rather than rewriting entire files from scratch.
- **No Unsolicited Terminal Runs:** Do NOT run `flutter test`, `flutter build`, `flutter pub get`, or launch simulators automatically unless explicitly asked in the user's prompt.
- **Batch Changes in One Turn:** Complete all requested edits across files in a single cohesive pass without iterative self-check loops or redundant verification reads.
- **Concise Responses:** Keep chat explanations brief (3–5 bullet points max); do not paste large code blocks in chat after already writing them to files.
