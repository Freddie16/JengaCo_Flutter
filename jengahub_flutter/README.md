# JengaHub Flutter (Android)

Construction management app for Kenya — Flutter frontend connecting to the JengaHub Node.js/Express backend.

---

## Prerequisites

- Flutter SDK 3.x → https://docs.flutter.dev/get-started/install
- Android Studio with Android SDK (API 21+)
- A running JengaHub backend (Render or local)

---

## Setup

### 1. Get dependencies
```bash
flutter pub get
```

### 2. Set your Groq API key

The app uses Groq AI for the construction assistant. Pass your key at build time:

```bash
# Debug
flutter run --dart-define=GROQ_API_KEY=gsk_your_key_here

# Release APK
flutter build apk --dart-define=GROQ_API_KEY=gsk_your_key_here
```

Get a free key at https://console.groq.com

### 3. Set your backend URL

Open `lib/utils/constants.dart` and update:
```dart
static const String baseUrl = 'https://jengahub-api.onrender.com/api';
```

For local development:
```dart
// Android emulator
static const String baseUrl = 'http://10.0.2.2:5000/api';

// Physical device on same WiFi
static const String baseUrl = 'http://192.168.x.x:5000/api';
```

---

## Run

```bash
# Debug on connected device/emulator
flutter run --dart-define=GROQ_API_KEY=gsk_your_key_here

# Build release APK
flutter build apk --release --dart-define=GROQ_API_KEY=gsk_your_key_here

# APK location after build:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## App Structure

```
lib/
├── main.dart                    # Entry point, providers, router
├── models/models.dart           # User, Project, Material, Milestone, Fundi, Permit
├── services/
│   ├── api_service.dart         # All HTTP calls to backend
│   └── groq_service.dart        # Groq AI (llama-3.3-70b)
├── providers/
│   ├── auth_provider.dart       # Login/register/session
│   └── project_provider.dart   # Project CRUD + selection
├── screens/
│   ├── auth/auth_screen.dart    # Login + Register
│   ├── home/home_screen.dart    # Bottom nav + project switcher
│   ├── dashboard/               # Budget overview + chart + activity
│   ├── materials/               # Material ledger CRUD
│   ├── milestones/              # Escrow milestone tracker
│   ├── fundis/                  # Worker directory + search
│   └── permits/                 # NCA/NEMA/County permit tracker
├── widgets/app_widgets.dart     # GlassCard, StatusBadge, AppTextField, etc.
└── utils/
    ├── constants.dart           # Colors, base URL
    └── formatters.dart          # KES currency, dates, percentages
```

---

## Backend API

Base URL: `https://jengahub-api.onrender.com/api`

| Method | Endpoint | Auth |
|--------|----------|------|
| POST | /auth/register | ❌ |
| POST | /auth/login | ❌ |
| GET | /auth/me | ✅ |
| GET/POST | /projects | ✅ |
| GET/PATCH/DELETE | /projects/:id | ✅ |
| GET/POST | /projects/:id/materials | ✅ |
| GET/POST | /projects/:id/milestones | ✅ |
| GET | /fundis | ✅ |
| POST | /fundis | ✅ |
| GET | /projects/:id/permits | ✅ |
| PATCH | /projects/:id/permits/:pid | ✅ |
| GET | /projects/:id/activity | ✅ |

---

## Features

- **Auth** — Register (Homeowner / Contractor / Diaspora), Login, JWT session persisted
- **Projects** — Create, switch between multiple projects
- **Dashboard** — Budget progress bar, spending line chart, recent activity feed
- **Materials** — Log deliveries with item/qty/unit/cost, verify entries, delete
- **Milestones** — Escrow tracker: Pending → Approved → Paid flow
- **Fundis** — Worker directory with search, category filter, register new
- **Permits** — NCA / NEMA / County permit tracker with status progression
