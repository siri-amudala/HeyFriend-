# Phase 1: Setup

This document records the design and execution steps for Phase 1 Setup of the **HeyFriend** AI Voice Mental Health Companion application.

---

## 1. Project Initialization
The Flutter application was initialized inside the root workspace directory:
* **Project Name**: `heyfriend`
* **Organization**: `com.heyfriend`
* **Target Platforms**: Android, iOS, Windows, macOS, Linux, Web.

---

## 2. Directory Structure
A clean architecture feature-based structure has been created inside the `lib/` directory to structure our components logically and separate core capabilities from individual features.

```text
lib/
├── main.dart                      # App entry point, env loading & Supabase init
├── core/                          # Cross-cutting concerns & shared services
│   ├── errors/                    # Custom failure and exception structures
│   ├── network/                   # Client setups and raw network utilities
│   ├── services/                  # Global services (Supabase service, local cache)
│   ├── theme/                     # App custom styling, colors, and styling rules
│   └── utils/                     # Formatting, extensions, constant files
└── features/                      # Domain-specific functional features
    ├── auth/                      # Authentication & profile management
    │   ├── data/                  # Models, Data Sources & Repository impls
    │   ├── domain/                # Entities, Usecases & Repository definitions
    │   └── presentation/          # BLoC, Pages, Widgets
    ├── chat/                      # Voice Recording, STT, AI Brain, TTS
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── goals/                     # Goal setting & progress tracking
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── life_events/               # Timeline tracking of life achievements & events
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    └── insights/                  # Growth dashboards, stress triggers, and reports
        ├── data/
        ├── domain/
        └── presentation/
```

All directories contain `.gitkeep` files to ensure they are tracked by version control systems before source files are created.

---

## 3. Dependency Packages
The `pubspec.yaml` was configured with the following dependencies required to implement the MVP:

| Dependency | Version | Purpose |
| :--- | :--- | :--- |
| `supabase_flutter` | `^2.8.0` | Supabase integration for DB actions, authentication, and file storage. |
| `flutter_bloc` | `^8.1.3` | Enforce clean architectural state flow via the BLoC pattern. |
| `equatable` | `^2.0.5` | Simple equality comparisons for models, entities, and states. |
| `get_it` | `^7.6.0` | Service locator for managing dependency injection. |
| `google_generative_ai` | `^0.4.0` | Direct SDK integrations for Gemini 2.5 Flash LLM conversations. |
| `record` | `^5.1.2` | High-quality audio recording to local file formats. |
| `audioplayers` | `^6.0.0` | Playback of AI responses and local audio events. |
| `path_provider` | `^2.1.3` | Safe device storage directories lookup for audio cache files. |
| `permission_handler` | `^11.3.1` | Cross-platform permission requests (Microphone, Storage). |
| `dartz` | `^0.10.1` | Functional programming helper types (e.g. `Either` for errors). |
| `intl` | `^0.19.0` | DateTime formatting and parsing support. |
| `flutter_dotenv` | `^5.1.0` | Loading environment configurations from local files. |
| `google_fonts` | `^6.2.1` | Out-of-the-box usage of the premium 'Outfit' and 'Inter' font families. |

---

## 4. Supabase DB Schema
A SQL file [supabase_schema.sql](file:///c:/Users/amuda/OneDrive/Desktop/HeyFriend/supabase_schema.sql) has been created to scaffold the database.
Tables created:
1. `profiles`: Extension of Supabase's `auth.users` for personal biography, education, age, gender, interests, and aspirations.
2. `conversations`: Header records for voice sessions, summarizing chat sessions and capturing aggregated emotional indicators.
3. `messages`: Single conversation turn tracking (user voice text, AI responses, and audio URLs).
4. `emotions`: Granular analytics logs for moods, intensities (Low, Medium, High), and sentiment tracking.
5. `memories`: Fact extractions containing preferences, goals, and relations mentioned by the user.
6. `life_events`: Chronological life timeline logs.
7. `goals`: Multi-tier goal logs (academic, career, health, personal) including completion levels and priority markers.
8. `reflection_sessions`: Reverse Talk Mode prompts and user reflections tracking.

*Note: Security rules (Row Level Security) have been enabled on all tables so users can access only their own records.*
*A trigger `on_auth_user_created` has been defined to auto-populate the `profiles` table on signup.*

---

## 5. Local Configuration Template
A `.env` template file has been placed in the root directory. To run the app, update the placeholders in `.env`:
```env
SUPABASE_URL=https://<your-project-id>.supabase.co
SUPABASE_ANON_KEY=<your-anon-key>
GEMINI_API_KEY=<your-gemini-key>
ELEVEN_LABS_API_KEY=<your-eleven-labs-key>
```

---

## 6. How to Deploy Database and Run
1. Go to your [Supabase Console](https://supabase.com).
2. Go to **SQL Editor** -> Click **New Query** -> Paste the content of `supabase_schema.sql` -> Click **Run**.
3. Create a Supabase Storage Bucket named `audio_messages` and make it public (or configure policy for authenticated reads/writes) to host voice files.
4. Modify the `.env` file in your workspace with your real API credentials.
5. Execute `flutter run` in your development terminal to run the setup dashboard page.
