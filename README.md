# URLGuard – Smart URL Security & Phishing Protection App

> **Browse Smart. Stay Protected.**

**URLGuard** is an intelligent URL security and phishing protection application designed to analyze website links before users visit them. Built using **Flutter** for modern Android devices and backed by a **Node.js Express** security API server, URLGuard detects phishing traps, malware payloads, suspicious domains, IP-based URLs, open redirects, and homograph character attacks in real time.

---

## 🛡️ Core Features

- **Smart URL Scanner**: Enter URLs manually or paste from the clipboard with syntax normalization and real-time scanning radar animations.
- **10-Module Heuristic & Threat Detection Engine**:
  1. *Phishing Keyword & Pattern Trap Analysis* (`login`, `bank`, `paypal-security`)
  2. *Malware & Dangerous File Payload Detection* (`.exe`, `.scr`, `.bat`, `.apk`)
  3. *Suspicious TLD & Subdomain Depth Inspection* (`.zip`, `.mov`, `.top`, `.xyz`)
  4. *HTTPS Encryption Scheme Check*
  5. *SSL & Transport Protocol Verification*
  6. *Domain Reputation & Structural Complexity Check*
  7. *Open Redirect Query Parameter Analysis*
  8. *URL Shortener Detection* (`bit.ly`, `tinyurl.com`, `t.co`)
  9. *Raw IP Address Host URLs* (`http://192.168.1.1`)
  10. *Homograph & Punycode Character Spoofing* (`xn--`, `paypaI`, `g00gle`)
- **Risk Scoring System (0–100)**: Categorizes links into **SAFE** (0-24), **SUSPICIOUS** (25-49), **DANGEROUS** (50-74 / 75-100), or **UNKNOWN**, complete with documented risk explanations.
- **Android Link Protection & Share Intent**: Intercepts links shared via Android's native Share Menu (`android.intent.action.SEND`) and web link handlers (`VIEW`).
- **QR Code Scanner**: Integrated camera scanner using `mobile_scanner` to scan and inspect QR links instantly.
- **Scan History & Search**: Searchable scan logs with filter tabs (**All**, **Safe**, **Suspicious**, **Dangerous**), swipe-to-delete, and bulk clear history.
- **Security Activity Analytics**: Threat distribution charts and category breakdown summaries.
- **Trusted Websites Whitelist**: Custom domain allowlist manager for internal or corporate domains.
- **Node.js Express Security Server**: Dedicated backend service providing rate-limiting, SSRF validation, Google Web Risk API, and VirusTotal API integration with graceful local fallback.

---

## 📱 Application Screens (10 Screens)

1. **Splash Screen**: Animated glowing shield logo and app tagline.
2. **Onboarding Screen**: 3 interactive slides introducing protection features.
3. **Home Dashboard**: Real-time protection status toggle, quick link scanner, security statistics, and recent activity.
4. **URL Security Scanner**: Dedicated scanner tab with manual input, clipboard paste, and multi-stage analysis progress.
5. **Scan Result Screen**: Distinct visual indicators for SAFE, SUSPICIOUS, DANGEROUS, UNKNOWN, risk score gauge, safe opening / caution warning dialogs, and itemized check details.
6. **Scan History**: Full historical records with search bar, status filters, and swipe-to-delete.
7. **QR Code Scanner**: Viewfinder camera for scanning QR codes and auto-analyzing extracted links.
8. **Security Activity**: Threat distribution stats, risk percentage meters, and category insights.
9. **Trusted Domains**: Add and manage custom allowed domains with override disclaimers.
10. **Settings & Privacy**: Real-time protection controls, theme preferences (Dark Mode / Light Mode), storage management, and app details.

---

## 🏗️ Architecture & Project Structure

The project follows Clean Architecture with a **Feature-First** folder layout:

```text
url_guard/
├── android/                   # Native Android configuration (Share Intent & Link handling)
├── lib/
│   ├── core/                  # Theme, Colors, Constants, Utilities, Errors, Reusable Widgets
│   │   ├── constants/         # AppColors (Cyber dark palette), AppConstants
│   │   ├── errors/            # Failure error classes
│   │   ├── theme/             # AppTheme (Material 3 Dark Cybersecurity Theme)
│   │   ├── utils/             # UrlUtils (parsing, normalization, IP/homograph checks)
│   │   └── widgets/           # CustomCard, StatusBadge, RiskScoreGauge, CyberButton, GlowingShield
│   ├── features/              # Modular UI Screens & Presentation logic
│   │   ├── dashboard/         # Home Dashboard & MainShell navigation
│   │   ├── history/           # Scan History screen & filter logic
│   │   ├── onboarding/        # Splash & Onboarding screens
│   │   ├── qr_scanner/        # QR Camera Scanner screen
│   │   ├── scanner/           # URL Scanner & Detailed Scan Result screens
│   │   ├── security_activity/ # Analytics screen
│   │   ├── settings/          # Settings screen
│   │   └── trusted_domains/   # Trusted Whitelist screen
│   ├── services/              # Infrastructure & Data Layer Services
│   │   ├── api/               # ScannerApiClient (Dio client for Node.js API)
│   │   ├── notifications/     # ShareIntentService (Android Share Intent listener)
│   │   ├── storage/           # StorageService (Hive local database)
│   │   └── url_analysis/      # SecurityEngine & LocalHeuristicEngine (10 detection modules)
│   ├── shared/                # Data Models & Riverpod State Providers
│   │   ├── models/            # SecurityReport, CheckResult, ThreatDetail, ScanHistory, UserSettings
│   │   └── providers/         # Storage & Settings Riverpod State Notifiers
│   └── main.dart              # Flutter Entry Point
└── server/                    # Node.js Express Backend Security API
    ├── controllers/           # Scan controller logic
    ├── routes/                # Express routes (`POST /api/v1/scan`)
    ├── services/              # Google Web Risk & VirusTotal proxy services
    ├── utils/                 # SSRF validation & security helpers
    ├── index.js               # Express server entry point
    └── package.json           # Node.js backend dependencies
```

---

## 🛠️ Tech Stack & Dependencies

### Frontend (Flutter)
- **Framework**: Flutter (Dart 3.x) with Material Design 3
- **State Management**: Flutter Riverpod (`flutter_riverpod`)
- **Networking**: Dio (`dio`)
- **Local Database**: Hive & Hive Flutter (`hive`, `hive_flutter`, `path_provider`)
- **QR Scanner**: Mobile Scanner (`mobile_scanner`)
- **Android Intent & Links**: Receive Sharing Intent (`receive_sharing_intent`), App Links (`app_links`), URL Launcher (`url_launcher`)
- **UI Components**: Google Fonts (`google_fonts`), Percent Indicator (`percent_indicator`), Intl (`intl`)

### Backend (Node.js)
- **Framework**: Express.js
- **Security & Utilities**: Helmet (`helmet`), CORS (`cors`), Express Rate Limit (`express-rate-limit`), Axios (`axios`), Dotenv (`dotenv`)

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (v3.27+ / v3.47+)
- Android Studio / VS Code with Flutter extension
- Node.js (v18+ recommended) for running the backend API server

### 1. Flutter App Setup

```bash
# Clone the repository
git clone https://github.com/your-username/url_guard.git
cd url_guard

# Install Flutter dependencies
flutter pub get

# Run the Flutter application
flutter run
```

### 2. Node.js Backend API Setup (Optional for Remote Threat Intel)

```bash
# Navigate to the server folder
cd server

# Install Node.js dependencies
npm install

# (Optional) Create .env file based on .env.example
# Add your Google Web Risk & VirusTotal API keys
cp .env.example .env

# Start the Express server (runs on http://localhost:3000)
npm start
```

*Note: If the Node.js server is not running, URLGuard seamlessly defaults to its built-in 10-module Local Heuristic Engine.*

---

## 🔒 Security & Privacy

- **No Data Harvesting**: Scanned URLs and history remain strictly stored on your local device via encrypted Hive boxes.
- **SSRF Protection**: The backend blocks target requests pointing to local or internal network IP ranges.
- **Graceful Security Fallback**: Clean scans require active heuristic verification; failed network requests produce an `UNKNOWN` or fallback heuristic state rather than false `SAFE` claims.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for details.
