# Engage (`engage-frontend`) – Technical Developer Documentation

| Metadata Field | Value |
| :--- | :--- |
| **Document Title** | Expo Application – Technical Developer Documentation |
| **Document Type** | Software Engineering and Operations Manual |
| **Application Name** | Engage (`engage-frontend` / Android Package: `com.wb.engage`) |
| **Documentation Version** | 1.2 (Added Remote Migration & Restoration Runbook) |
| **Date Generated** | November 26, 2026 |
| **Target Audience** | County IT Engineers, Software Developers, Technical Leads, QA Engineers, and DevOps Engineers |

---

## Table of Contents

1. [Section 1: Project Overview](#section-1-project-overview)
2. [Section 2: Development Environment Setup](#section-2-development-environment-setup)
3. [Section 3: Project Structure and Codebase Navigation](#section-3-project-structure-and-codebase-navigation)
4. [Section 4: Application Architecture](#section-4-application-architecture)
5. [Section 5: Expo Configuration and Customization](#section-5-expo-configuration-and-customization)
6. [Section 6: Dependencies and Package Management](#section-6-dependencies-and-package-management)
7. [Section 7: Environment Variables and Configuration Management](#section-7-environment-variables-and-configuration-management)
8. [Section 8: API and Backend Integration](#section-8-api-and-backend-integration)
9. [Section 9: Troubleshooting and Debugging Guide](#section-9-troubleshooting-and-debugging-guide)
10. [Section 10: Common Developer Commands and Operations](#section-10-common-developer-commands-and-operations)
11. [Section 11: Testing and Quality Assurance](#section-11-testing-and-quality-assurance)
12. [Section 12: Building and Deployment](#section-12-building-and-deployment)
13. [Section 13: Security and Production Readiness](#section-13-security-and-production-readiness)
14. [Section 14: Performance Optimization and Maintenance](#section-14-performance-optimization-and-maintenance)
15. [Section 15: Customization and Extension Cookbook](#section-15-customization-and-extension-cookbook)
16. [Section 16: Maintenance, Version Control, and Release Management](#section-16-maintenance-version-control-and-release-management)
17. [Section 17: Technical Risks and Recommendations (With Code Patches)](#section-17-technical-risks-and-recommendations-with-code-patches)
18. [Section 18: Developer Quick Reference](#section-18-developer-quick-reference)
19. [Section 19: Remote Server Site & Database Migration Runbook](#section-19-remote-server-site--database-migration-runbook)

---

## Section 1: Project Overview

### 1.1 Application Purpose and Business Functionality

**Engage** (`engage-frontend`) is a cross-platform mobile and web civic engagement application built for Kenyan County Governments. It provides an offline-first public participation and field data collection frontend powered by a headless **Frappe Framework** backend (`participatory_backend` app).

Key business capabilities include:

* **Public Citizen Participation Portal:** Allows unauthenticated citizens (Guest mode) to browse published county engagements (Surveys, Submissions, Quick Polls, Discussion Forums, Guestbooks), read civic resources (County Budget & Finance Bill, CIDP/ADP, Public Notices), and submit feedback forms.
* **Dynamic Metadata-Driven Form Engine:** Dynamically renders Frappe DocType schemas into native mobile and web forms without hardcoded screens, supporting 20+ Frappe field types, dynamic visibility/mandatory/read-only rules (`depends_on`), and Python-to-JavaScript formula transpilation.
* **Offline-First Field Data Collection:** Captures drafts automatically per keystroke into local SQLite (Android/iOS) or AsyncStorage (Web), queues offline submissions, detects concurrency conflicts (`TimestampMismatchError`), and synchronizes automatically when connectivity resumes.
* **Offline Geospatial Mapping:** Supports GeoJSON (`Point`, `Polygon`, `LineString`) capture via embedded Leaflet WebViews with Wi-Fi-only pre-downloading of OpenStreetMap tiles for Kenya (`KENYA_BBOX`).
* **Bilingual Localization (EN/SW):** Full English (`en`) and Kiswahili (`sw`) UI localization paired with dynamic server-side Frappe field label overrides.
* **Multi-Tenant Backend Configuration:** Runtime server URL configuration (`server-setup.tsx`) allowing a single compiled binary to connect to different county Frappe instances.

### 1.2 Supported Platforms

Configured in `app.json` under `expo.platforms`:

* **Android:** Native builds (`com.wb.engage`) via EAS Build or local Gradle (`expo run:android`).
* **iOS:** Native builds via EAS Build or Xcode (`expo run:ios`).
* **Web:** Static Single Page Application (`output: "static"`, Metro bundler, base path `/citizen`) served via Nginx in Docker.

### 1.3 Technology Stack

| Technology | Version | Purpose | Where It Is Used |
| :--- | :--- | :--- | :--- |
| **Expo SDK** | `~57.0.33` (`57.0.0` in `app.json`) | Universal React Native framework, native module APIs, and static web bundling | `app.json`, `package.json`, throughout `src/` |
| **React Native** | `0.86.3` | Cross-platform native UI rendering engine | All screens and components in `src/` |
| **React** | `19.2.3` | Component UI library (with React Compiler enabled) | `app.json` (`reactCompiler: true`), all `.tsx` files |
| **TypeScript** | `~6.0.3` | Static typing with strict mode enabled (`@/*` path alias) | `tsconfig.json`, all `.ts` and `.tsx` source files |
| **Expo Router** | `~57.0.31` | File-based routing with typed routes and `/citizen` base URL | `package.json` (`expo-router/entry`), `src/app/` |
| **Frappe JS SDK** | `^1.14.1` | Headless RPC (`call`), database (`db`), and cookie session auth (`auth`) client | `src/api/frappeClient.ts`, `src/api/doctype.ts`, `src/context/AuthContext.tsx` |
| **Axios** | `^1.20.0` | HTTP client underlying `frappe-js-sdk` with dynamic `baseURL` interceptor | `src/api/frappeClient.ts` |
| **Expo SQLite** | `~57.0.5` | Native offline relational persistence using Write-Ahead Logging (`WAL`) | `src/db/storage.native.ts` |
| **AsyncStorage** | `2.2.0` | Web offline persistence fallback and runtime server URL persistence | `src/db/storage.web.ts`, `src/utils/serverConfig.ts` |
| **Expo SecureStore** | `~57.0.3` | Encrypted native storage for authenticated user profile metadata | `src/services/authStorage.ts` |
| **NetInfo** | `12.0.1` | Network reachability and Wi-Fi connection detection for sync and map tiles | `src/services/syncEngine.ts`, `src/utils/tileDownloader.ts`, `src/components/AppHeader.tsx` |
| **i18next / react-i18next** | `^26.4.0` / `^17.0.12` | Bilingual English (`en`) and Kiswahili (`sw`) translation management | `src/locales/i18n.ts`, `src/locales/en.json`, `src/locales/sw.json` |
| **TanStack React Query** | `^5.102.8` | Instantiated in root layout (`QueryClient` declared; *not yet wired to provider*) | `src/app/_layout.tsx` |
| **React Native WebView** | `13.16.1` | Renders Leaflet maps (`GeoLocationField`) and signature pads on native | `src/components/form/GeoLocationField.tsx`, `SignatureField.native.tsx` |
| **Expo Print & Sharing** | `~57.0.2` / `~57.0.26` | HTML-to-PDF document export and native OS share sheet / web print dialog | `src/utils/pdfExport.ts` |
| **Expo FileSystem** | Bundled with Expo 57 | Native directory/file operations for offline OSM map tile caching | `src/utils/tileCache.ts`, `src/utils/tileDownloader.ts` |

### 1.4 High-Level Application Workflow

1. **Boot & Initialization (`src/app/_layout.tsx`):** Initializes i18n, SQLite/AsyncStorage (`initStorage()`), hydrates the Frappe server URL from AsyncStorage (`initServerUrl()`), starts the `NetInfo` background sync listener (`syncEngine.init()`), and fetches county branding/theme from `Engage Settings`.
2. **Server Discovery (`src/app/index.tsx` -> `src/app/server-setup.tsx`):** On first launch, if no server URL is stored and `EXPO_PUBLIC_FRAPPE_URL` is unset, redirects to `/server-setup` to validate connectivity against `/api/method/ping`. Otherwise redirects to `/engagements`.
3. **Citizen Portal & Staff Access (`src/app/engagements/`):** Public users view open county engagements and open dynamic data entry forms (`/document-entry`). Staff can log in (`/login`) to view submitted records across DocTypes (`/document-list`, `/(tabs)/records`), manage conflicts, or configure offline maps (`/profile`).
4. **Offline Capture & Sync (`src/hooks/useFrappeForm.ts` & `src/services/syncEngine.ts`):** Every field edit writes an auto-saved `LOCAL_*` draft (`is_draft = 1`). Submitting calls `participatory_backend.api.sync_record`. If offline or failed, the record remains flagged `is_draft = 1` until `syncEngine` pushes it upon reconnection.

---

## Section 2: Development Environment Setup

### 2.1 Prerequisites and Tooling

* **Node.js:** Node.js **20.x LTS or 24.x** (Confirmed: `deploy/Dockerfile` builds with `node:24.12-alpine`, and `react-native@0.86.3` / `expo@57` require Node >= 20.19.4).
* **Package Manager:** **npm** (Confirmed via `package-lock.json` and `npm ci` in `deploy/Dockerfile`).
* **JDK (for local Android builds):** OpenJDK **17** (`JAVA_HOME` configured) required by Android Gradle Plugin for React Native 0.86.
* **Android Studio (for Android development):** Android Studio Koala/Ladybug or newer with Android SDK Platform 35/36, Android SDK Build-Tools, and an Android Virtual Device (AVD).
* **Xcode (for iOS development, macOS only):** Xcode 16+ with iOS Simulator and CocoaPods (`sudo gem install cocoapods`).

### 2.2 Global CLI Installation

Install EAS CLI globally (project eas.json requires >= 27.10.0):

```bash
# Install EAS CLI globally (project eas.json requires >= 27.10.0)
npm install -g eas-cli

# Verify versions
node -v
npm -v
eas --version
```

### 2.3 Repository Setup and Dependency Installation

```bash
# 1. Clone the repository (replace with your county Git remote URL)
git clone <repository-url> engage-frontend
cd engage-frontend

# 2. Install exact locked dependencies from package-lock.json
npm ci

# Or for standard development installation:
npm install
```

### 2.4 Environment Configuration

```bash
# Copy the sample environment file
cp .env.sample .env
```

Edit `.env` to point to your local or staging Frappe backend instance:

```dotenv
# Android Emulator loopback IP to host machine's port 8000
EXPO_PUBLIC_FRAPPE_URL_NATIVE=http://10.0.2.2:8000
EXPO_PUBLIC_FRAPPE_URL_WEB=http://localhost:8000
EXPO_PUBLIC_FRAPPE_URL=http://localhost:8000
```

> **Architect Note:** On Android Emulators, `localhost` refers to the emulator itself; use `http://10.0.2.2:8000` (or your machine's LAN IP, e.g., `http://192.168.x.x:8000`) to reach a Frappe bench running on your host machine, or configure the URL directly in the app's **Server Setup** screen (`/server-setup`).

### 2.5 Starting the Application Locally

```bash
# Start Metro bundler with interactive terminal menu
npx expo start

# Start Metro bundler with cache cleared (recommended after .env or babel/metro changes)
npx expo start -c

# Start specifically for Web (opens browser with COOP/COEP WASM headers enabled)
npm run web

# Build and run native Android app on connected device/emulator (requires Android SDK & JDK 17)
npm run android

# Build and run native iOS app on Simulator (macOS only, requires Xcode)
npm run ios
```

### 2.6 Expo Go vs. Development Builds

* **Expo Go:** Useful for rapid UI layout checks, **but limited** because `engage-frontend` uses native SQLite (`expo-sqlite`), `expo-secure-store`, `react-native-webview`, and `realm` (`^20.2.0` is listed in `package.json`). Version mismatches between Expo Go and SDK 57 (`react-native@0.86.3`) or native module requirements make **Development Builds** the recommended standard.
* **Development Builds (`expo-dev-client`):** Compile a custom native debug binary using `npx expo run:android` / `npx expo run:ios` or `eas build --profile development --platform android`, then connect to `npx expo start --dev-client`.

---

## Section 3: Project Structure and Codebase Navigation

### 3.1 Directory Tree

```text
engage-frontend/
├── app.json                          # Expo app manifest, plugins, baseUrl (/citizen), EAS projectId
├── eas.json                          # EAS Build profiles (development, preview, production)
├── metro.config.js                   # Metro bundler config (WASM/MJS support & COOP/COEP headers)
├── tsconfig.json                     # TypeScript strict config & @/* path aliases
├── package.json                      # Dependencies & npm scripts
├── eslint.config.js                  # Flat ESLint v9 config (TypeScript, React Hooks, Prettier)
├── .eslintrc.js                      # Legacy ESLint config file (coexists with eslint.config.js)
├── babel.config2.js                  # Secondary Babel config with transform-import-meta plugin
├── .env / .env.sample                # Environment variables for Frappe backend URLs
├── deploy/
│   ├── Dockerfile                    # Multi-stage Node 24 -> Nginx Alpine production web image
│   └── nginx.conf                    # Nginx SPA fallback & immutable /_expo/ static asset caching
├── .github/workflows/
│   └── build-docker-image.yml        # GitHub Actions workflow building Docker image on push/PR to main
├── assets/
│   ├── expo.icon/                    # iOS layered icon assets & icon.json
│   └── images/                       # App icons, splash screen, adaptive icons, tab icons
└── src/
    ├── global.css                    # Global CSS imported by theme constants
    ├── api/
    │   ├── doctype.ts                # RPC wrappers for participatory_backend.api.* endpoints
    │   ├── frappeClient.ts           # Dynamic ES6 Proxy wrapper around FrappeApp SDK & Axios
    │   ├── settings.ts               # Fetches "Engage Settings" singleton DocType
    │   └── translationService.ts     # Server translation loader stub (currently returns {})
    ├── app/                          # Expo Router file-based routes
    │   ├── _layout.tsx               # Root layout: storage/URL init, providers, Auth guard, Header/Footer
    │   ├── index.tsx                 # Entry redirector (/server-setup vs /engagements)
    │   ├── server-setup.tsx          # Runtime Frappe URL configuration & /api/method/ping tester
    │   ├── login.tsx                 # Staff login, Guest continuation, & Forgot Password modal
    │   ├── profile.tsx               # User profile, EN/SW switcher, server URL link, offline map tiles
    │   ├── document-entry.tsx        # Dynamic form capture screen for any Frappe DocType
    │   ├── document-list.tsx         # Authenticated/offline document browser with search & sync
    │   ├── preview-form.tsx          # Form preview route mirroring document-entry
    │   ├── explore.tsx               # Template starter explore screen (unused in main flow)
    │   ├── +not-found.tsx            # Custom 404 fallback route
    │   ├── (tabs)/                   # Tab layout group (currently commented out in root Stack)
    │   │   ├── _layout.tsx
    │   │   ├── index.tsx
    │   │   └── records.tsx
    │   └── engagements/              # Public Citizen Engagement Portal routes
    │       ├── index.tsx             # Portal home: hero banner, category filters, engagement cards, info modals
    │       └── [id].tsx              # Engagement detail & submissions list with pagination/filtering
    ├── components/
    │   ├── AppHeader.tsx             # Global header: county logo, offline badge, EN/SW modal, login/profile
    │   ├── AppFooter.tsx             # Responsive county civic footer & constitutional resource modals
    │   ├── ConflictResolverModal.tsx # Side-by-side field diff & merge modal for sync conflicts
    │   ├── DynamicFormRenderer.tsx   # Core dynamic form orchestrator, toolbar, fetch_from, PDF & conflict handling
    │   ├── HeaderWithBack.tsx        # Reusable sub-screen header with back navigation
    │   ├── Loader.tsx                # Standardized ActivityIndicator wrapper
    │   ├── OfflineTileDownloadControl.tsx # Standalone Wi-Fi offline tile downloader button
    │   ├── WatermarkGridOverlay.tsx  # Diagonal repeating text/image watermark overlay on forms
    │   ├── form/                     # Frappe DocField-specific input components (27 files)
    │   └── ui/                       # Reusable UI primitives (Buttons, Containers, DialogModal, SyncBanner, etc.)
    ├── constants/
    │   └── theme.ts                  # Light/dark color tokens, platform fonts, spacing scale
    ├── context/
    │   ├── AuthContext.tsx           # Session auth state, RBAC roles, login/logout/password reset
    │   ├── DialogContext.tsx         # Imperative alert, error, confirm, and multi-field prompt dialogs
    │   ├── EngageSettingsContext.tsx # Global provider for county branding & settings
    │   └── ThemeContext.tsx          # Dynamic backend-driven theme colors with local cache fallback
    ├── db/
    │   ├── index.ts                  # Shared TypeScript interfaces (QueueItem, ConflictRecord, LocalRecord)
    │   ├── storage.native.ts         # Expo SQLite WAL database driver for Android/iOS
    │   └── storage.web.ts            # AsyncStorage JSON collection driver for Web
    ├── hooks/
    │   ├── useFrappeForm.ts          # Form schema loading, validation, auto-drafting, Rating normalization, submit/delete
    │   ├── useFormulaEvaluator.ts    # Reactive formula recalculation hook for main & child table fields
    │   ├── useEngageSettings.ts      # Stale-while-revalidate settings hook syncing i18n language
    │   └── use-theme.ts / use-color-scheme*.ts # Light/dark scheme hooks
    ├── locales/
    │   ├── i18n.ts                   # i18next initialization with expo-localization device detection
    │   ├── en.json                   # English translation dictionary
    │   └── sw.json                   # Kiswahili translation dictionary
    ├── services/
    │   ├── authStorage.ts            # Platform-aware SecureStore (native) / localStorage (web) user persistence
    │   ├── syncEngine.ts             # Active NetInfo background sync engine for offline drafts
    │   └── syncEngine_OLD.ts         # Legacy queue-based sync engine (retained in repo, inactive)
    └── utils/
        ├── common.ts                 # Local ID display formatter & Frappe relative image URI resolver
        ├── errorUtils.ts             # Maps Frappe/network exceptions to localized i18n messages
        ├── evaluator.ts              # Python-to-JS transpiler & isolated formula/depends_on evaluator
        ├── evaluator_v0.ts           # Legacy formula evaluator (retained in repo, inactive)
        ├── fieldValue.ts             # Offline-first fetch_from value resolver
        ├── getTranslatedLabel.ts     # 3-tier field label resolver & DocFieldSchema TypeScript definitions
        ├── linkFieldMeta.ts          # Resolves target DocType title_field & search_fields metadata
        ├── pdfExport.ts              # Generates HTML print templates & exports PDF via expo-print/sharing
        ├── reloadLatestDoc.ts        # Hook to re-fetch latest server doc on TimestampMismatchError
        ├── serverConfig.ts           # AsyncStorage + in-memory cache for dynamic Frappe server URL
        ├── tileCache.ts              # Calculates & clears cached OSM map tiles (FileSystem & CacheStorage)
        └── tileDownloader.ts         # Bounding-box tile math & Wi-Fi-gated batch tile downloader
```

### 3.2 Key Directories and Modification Impact

| Path | Responsibility | Safe to Customize? | Impact of Changing |
| :--- | :--- | :--- | :--- |
| `src/app/` | File-based routes and navigation guards (`_layout.tsx`) | Yes (with caution in `_layout.tsx`) | Modifying `isPublicRoute` in `src/app/_layout.tsx` directly alters citizen vs. staff access control. |
| `src/api/` | Backend RPC communication and dynamic SDK Proxy | Yes | Changing method names in `src/api/doctype.ts` requires matching Python whitelisted methods in Frappe's `participatory_backend`. |
| `src/components/form/` | Field-level UI widgets mapped by `FormFieldRenderer.tsx` | Yes | Adding new Frappe `fieldtype` support requires updating both `FormFieldRenderer.tsx` and `DocFieldType` in `src/utils/getTranslatedLabel.ts`. |
| `src/db/` | Platform-specific offline storage (`storage.native.ts` & `storage.web.ts`) | Caution | Both files must export identical function signatures (`initStorage`, `getLocalDocList`, `updateLocalRecord`, `saveLocalDocList`, `deleteLocalRecord`, `getCachedAppTheme`, `saveAppTheme`) so Metro platform resolution (`@/db/storage`) succeeds across Web and Native. |
| `src/hooks/useFrappeForm.ts` | Core form lifecycle, validation, Rating conversion, and CRUD | Caution | Alters validation, draft persistence, and submission payloads across every dynamic form in the app. |
| `src/utils/evaluator.ts` | Python-to-JS expression transpiler and `new Function` sandbox | Caution | Bugs in regex transpilation affect `depends_on`, `mandatory_depends_on`, `read_only_depends_on`, and computed `formula` fields. |
| `src/locales/` | English (`en.json`) and Kiswahili (`sw.json`) strings | Yes | Safe to add/edit keys; ensure parity between `en.json` and `sw.json`. |
| `app.json` & `metro.config.js` | Native permissions, plugins, `/citizen` base path, WASM headers | Caution | Changes to `app.json` plugins, icons, or package names require a native rebuild (`eas build` or `npx expo run:*`). |

---

## Section 4: Application Architecture

### 4.1 Executive Overview & System Architecture

`engage-frontend` implements a **cross-platform, metadata-driven, offline-first architecture** communicating with a headless **Frappe Framework** backend (`participatory_backend`). Rather than hardcoding domain-specific forms, the application fetches DocType JSON schemas (`participatory_backend.api.get_doctype`), dynamically constructs UI layouts, evaluates business rules locally on the device, persists records locally, and synchronizes asynchronously over HTTP/REST RPC calls.

```mermaid
graph TD
    subgraph Client ["Engage Client (Android / iOS / Web)"]
        UI["Expo Router Screens<br/>(engagements, document-entry, document-list, profile)"]
        FormEngine["Dynamic Form Engine<br/>(DynamicFormRenderer + useFrappeForm + FormFieldRenderer)"]
        Eval["Python-to-JS Transpiler<br/>(src/utils/evaluator.ts)"]
        Contexts["Context Providers<br/>(AuthContext, ThemeContext, EngageSettingsContext, DialogContext)"]
        Sync["Background Sync Engine<br/>(src/services/syncEngine.ts + NetInfo)"]
        Storage["Platform Storage Abstraction (@/db/storage)"]
        SQLite["Expo SQLite WAL<br/>(storage.native.ts)"]
        AsyncSt["AsyncStorage<br/>(storage.web.ts)"]
        SecureSt["SecureStore / localStorage<br/>(authStorage.ts)"]
        ServerCfg["Dynamic Server Proxy<br/>(frappeClient.ts + serverConfig.ts)"]
    end

    subgraph Backend ["Headless Frappe Backend (County Server)"]
        FrappeAPI["participatory_backend.api.*<br/>(get_doctype, sync_record, get_list, get_enriched_docs, delete_doc)"]
        FrappeCore["Frappe Core Auth & Client<br/>(login, logout, get_logged_user, User, Engage Settings)"]
        MariaDB[("Frappe MariaDB / Redis")]
    end

    UI --> FormEngine
    UI --> Contexts
    FormEngine --> Eval
    FormEngine --> Storage
    Contexts --> Storage
    Contexts --> SecureSt
    Sync --> Storage
    Storage --> SQLite
    Storage --> AsyncSt
    FormEngine --> ServerCfg
    Contexts --> ServerCfg
    Sync --> ServerCfg
    ServerCfg -->|HTTPS / JSON RPC + Cookies| FrappeAPI
    ServerCfg -->|HTTPS / JSON RPC + Cookies| FrappeCore
    FrappeAPI --> MariaDB
    FrappeCore --> MariaDB
```

### 4.2 Application Entry Point & Initialization Flow

* **Entry Point:** `package.json` defines `"main": "expo-router/entry"`, which mounts `src/app/_layout.tsx` as the root layout component.
* **Boot Sequence (`src/app/_layout.tsx`):**
  1. Calls `SplashScreen.preventAutoHideAsync()` at module load and imports `src/locales/i18n.ts` to detect device locale via `expo-localization`.
  2. Executes `Promise.all([initStorage(), initServerUrl()])` inside `useEffect` to create SQLite tables (on native) and hydrate the saved Frappe server URL from AsyncStorage before rendering routes.
  3. Initializes `syncEngine.init(TRACKED_DOCTYPES)` where `TRACKED_DOCTYPES = ["Customer", "Project Monitoring", "Adjudication Record"]`.
  4. Wraps the application tree in `ThemeProvider` -> `EngageSettingsProvider` -> `DialogProvider` -> `AuthProvider` -> `RootNavigationShell`.

```mermaid
sequenceDiagram
    participant Boot as App Boot (expo-router/entry)
    participant Layout as src/app/_layout.tsx
    participant DB as initStorage()
    participant Cfg as initServerUrl()
    participant Auth as AuthProvider
    participant Index as src/app/index.tsx

    Boot->>Layout: Mount Root Layout
    Layout->>Layout: Import i18n.ts & preventAutoHideAsync()
    par Parallel Hydration
        Layout->>DB: Open engage.db (WAL) / Web No-op
        Layout->>Cfg: Read @engage_app:frappe_server_url
    end
    DB-->>Layout: Ready
    Cfg-->>Layout: Ready
    Layout->>Layout: setDbReady(true) & syncEngine.init()
    Layout->>Auth: Mount AuthProvider (hydrates SecureStore + verifies session)
    Layout->>Index: Render initial route /
    Index->>Cfg: initServerUrl()
    alt No Server URL Configured
        Index-->>Layout: <Redirect href="/server-setup" />
    else Server URL Exists
        Index-->>Layout: <Redirect href="/engagements" />
    end
```

### 4.3 Navigation & Routing Architecture

Routing is powered by **Expo Router (`~57.0.31`)** with `typedRoutes: true` and `baseUrl: "/citizen"` (`app.json`).

* **Public Citizen Routes vs. Authenticated Staff Routes:** Inside `RootNavigationShell` (`src/app/_layout.tsx`), route access is governed by `isPublicRoute`:

```typescript
// src/app/_layout.tsx
// Annotate: Whitelisted routes accessible in Guest mode without an active Frappe session cookie.
const isPublicRoute =
  currentRoute === "login" ||
  currentRoute === "server-setup" ||
  currentRoute === "preview-form" ||
  currentRoute === "engagements" ||
  currentRoute === "document-entry";

if (!isLoggedIn && !isPublicRoute) {
  router.replace("/login");
}
```

* **Public Routes:** `/engagements` (portal home), `/engagements/[id]` (engagement submissions), `/document-entry` (citizen form submission & local draft capture), `/preview-form`, `/login`, and `/server-setup`.
* **Authenticated Routes:** `/document-list` (multi-DocType staff browser) and `/profile` (account settings, password change, offline tile downloads). *(Note: `src/app/profile.tsx` also includes a guest view fallback if navigated to directly, though `RootNavigationShell` redirects unauthenticated users to `/login` when `currentRoute === "profile"`).*
* **Layout Chrome:** `AppHeader` renders globally at the top of `RootNavigationShell`. `AppFooter` renders globally at the bottom except on `login`, `server-setup`, `document-entry`, and `preview-form` where keyboard space is prioritized.
* **Note on `(tabs)` Group:** While `src/app/(tabs)/` exists in the codebase, `<Stack.Screen name="(tabs)"/>` is commented out in `src/app/_layout.tsx` in favor of the flat civic portal `Stack` navigation.

```mermaid
flowchart TD
    Start(["App Launch (/)"]) --> CheckURL{"Server URL<br/>Configured?"}
    CheckURL -- No --> ServerSetup["/server-setup<br/>(Verify & Save URL)"]
    ServerSetup --> Engagements
    CheckURL -- Yes --> Engagements["/engagements<br/>(Public Citizen Portal)"]

    Engagements -->|Select Engagement| EngDetail["/engagements/[id]<br/>(Submissions & Drafts)"]
    EngDetail -->|New / Edit Entry| DocEntry["/document-entry<br/>(Dynamic Form Capture)"]
    Engagements -->|Header Login| Login["/login<br/>(Staff Auth / Guest / Reset)"]
    Login -->|Success| Engagements

    Engagements -->|Authenticated Staff| Guard{"isLoggedIn?"}
    Guard -- No --> Login
    Guard -- Yes --> DocList["/document-list<br/>(Multi-DocType Records)"]
    Guard -- Yes --> Profile["/profile<br/>(Settings, EN/SW, Offline Maps)"]
    DocList -->|New / Edit| DocEntry
```

### 4.4 Offline-First Persistence & Sync Engine

Metro automatically resolves `@/db/storage` to `src/db/storage.native.ts` on iOS/Android and `src/db/storage.web.ts` on Web:

* **Native Storage (`src/db/storage.native.ts`):** Uses `expo-sqlite` (`openDatabaseAsync("engage.db")`) with `PRAGMA journal_mode = WAL;` and three tables:
  * `local_records (name PRIMARY KEY, doctype, data TEXT, is_draft INTEGER, modified_loc TEXT)`
  * `sync_queue (id PRIMARY KEY, doctype, action, payload TEXT, created_at TEXT, status TEXT)`
  * `sync_conflicts (id PRIMARY KEY, doctype, doc_name, local_payload TEXT, server_payload TEXT, created_at TEXT)`
  * Uses synchronous atomic transactions (`db.withTransactionSync`) with prepared statements (`db.prepareSync`) for bulk collection replacement (`saveLocalDocList`).
* **Web Storage (`src/db/storage.web.ts`):** Stores JSON arrays per DocType under `@local_record:<DOCTYPE_UPPERCASE>` in `@react-native-async-storage/async-storage`, plus `@sync_queue`, `@sync_conflicts`, and `@app_theme`.
* **Draft Lifecycle & Synchronization (`src/services/syncEngine.ts`):**
  * When a user edits any field in `useFrappeForm.ts`, `setFieldValue` immediately persists an auto-saved record with `name: "LOCAL_<RANDOM>"` and `is_draft: 1`.
  * `syncEngine` subscribes to `NetInfo.addEventListener`. When `state.isConnected && state.isInternetReachable` transitions to true, `syncAll(docTypes)` iterates over local records with `is_draft === 1`, strips internal offline flags (`is_draft`, `local_id`, and `LOCAL_*` names), and posts them to `participatory_backend.api.sync_record`.
  * **Conflict Resolution:** If Frappe throws `exc_type === "TimestampMismatchError"`, `syncEngine` fetches the latest server copy via `getDoc()`, marks `pendingDoc.has_conflict = 1`, attaches `pendingDoc.server_version`, and `DynamicFormRenderer` opens `ConflictResolverModal.tsx` allowing the user to **Keep Local (Overwrite Server)**, **Use Server**, or **Merge Field-by-Field**.

### 4.5 Dynamic Form & Formula Transpilation Engine

* **`useFrappeForm` (`src/hooks/useFrappeForm.ts`):**
  * Fetches schema via `getDocTypeSchema(doctype)` and filters out layout-only markers (`Column Break`, `Tab Break`, `Fold`).
  * **Frappe Rating Normalization (`transformRatingFields`):** Frappe stores `Rating` fields as floats between `0.0` and `1.0` (e.g., `0.6` for 3/5 stars). `useFrappeForm` converts `0..1` to `0..maxStars` (`fromFrappe`) on load and converts `0..maxStars` back to `0..1` (`toFrappe`) before calling `saveDoc()`.
  * **Date/Time Normalization (`src/components/form/DateTimeField.tsx`):** Normalizes Frappe `timedelta` strings (e.g., `"9:30:00"` or `"09:30:00.000000"`) into zero-padded `"HH:mm:ss"` and prevents manual keyboard typing in favor of native pickers / HTML5 inputs.
* **`FormFieldRenderer` (`src/components/form/FormFieldRenderer.tsx`):** Maps Frappe `fieldtype` values (`Data`, `Select`, `Select Multiple`, `Check`, `Text`, `Small Text`, `Text Editor`, `Int`, `Float`, `Percent`, `Currency`, `Date`, `Datetime`, `Time`, `Link`, `HTML`, `HTML Editor`, `Section Break`, `Geolocation`, `Read Only`, `Table`, `Table MultiSelect`, `Email`, `Password`, `Rating`, `Signature`) to dedicated React Native components.
* **Python-to-JS Evaluator (`src/utils/evaluator.ts` & `src/hooks/useFormulaEvaluator.ts`):**
  * Strips `eval:` prefixes and transpiles Python expressions used in Frappe `depends_on`, `mandatory_depends_on`, `read_only_depends_on`, and custom `formula` attributes into JavaScript:
    * Ternary: `x if cond else y` $\rightarrow$ `((cond) ? (x) : (y))`
    * Constants: `None`, `True`, `False` $\rightarrow$ `null`, `true`, `false`
    * Logical operators: `not`, `and`, `or` $\rightarrow$ `!`, `&&`, `||`
    * Identity/Operators: `is not`, `is`, `**`, `//` $\rightarrow$ `!==`, `===`, `Math.pow()`, `Math.floor()`
    * Child table aggregates: `sum(doc.table, "col")`, `avg(...)`, `count(...)`, `min(...)`, `max(...)`.
  * Executes transpiled expressions inside an isolated `new Function("getValue", "context", ...)` wrapper using ES6 `Proxy` objects for `doc`, `row`, and `parent_doc` so missing properties safely resolve to `null` instead of throwing `TypeError`.

### 4.6 Authentication, RBAC & Multi-Tenant Server Configuration

* **Dynamic Server Proxy (`src/api/frappeClient.ts` & `src/utils/serverConfig.ts`):**
  * Exports ES6 `Proxy` wrappers (`frappeApp`, `db`, `auth`, `call`) that dynamically inspect `getServerUrl()` on every property/method access and recreate the underlying `FrappeApp` instance whenever the user changes the server URL.
  * Attaches an Axios request interceptor (`cachedFrappeApp.axios.interceptors.request.use`) that awaits `getServerUrlAsync()` to guarantee `config.baseURL` is hydrated from AsyncStorage before any HTTP request is dispatched.
* **Authentication & RBAC (`src/context/AuthContext.tsx` & `src/services/authStorage.ts`):**
  * Uses cookie-based session authentication (`useToken: false`) via `frappe-js-sdk`.
  * On login, authenticates via `auth.login({ username, password })`, verifies the session ID with `auth.getLoggedInUser()`, and queries `frappe.client.get` on the `User` DocType to extract `full_name`, `email`, and `roles[]`.
  * Persists the `FrappeUser` object to `expo-secure-store` on iOS/Android and `localStorage` on Web.
  * Role checks (e.g., `Administrator` or `System Manager` role) control record visibility (`canViewAllRecords` in `src/app/engagements/[id].tsx`) and deletion permissions (`deleteRecord` in `useFrappeForm.ts`).

```mermaid
sequenceDiagram
    participant User as Staff User
    participant Login as src/app/login.tsx
    participant AuthCtx as AuthContext
    participant Proxy as frappeClient Proxy
    participant Frappe as Frappe Backend
    participant Store as SecureStore / localStorage

    User->>Login: Enter username & password
    Login->>AuthCtx: login(username, password)
    AuthCtx->>Proxy: auth.login({ username, password })
    Proxy->>Frappe: POST /api/method/login (Session Cookie)
    Frappe-->>Proxy: 200 OK (Set-Cookie: sid=...)
    AuthCtx->>Proxy: auth.getLoggedInUser()
    Proxy->>Frappe: GET /api/method/frappe.auth.get_logged_user
    Frappe-->>AuthCtx: resolvedId (e.g. staff@county.go.ke)
    AuthCtx->>Proxy: call.get("frappe.client.get", { doctype: "User", name: resolvedId })
    Frappe-->>AuthCtx: User Doc (full_name, email, roles[])
    AuthCtx->>Store: saveAuthUser(userProfile)
    AuthCtx-->>Login: isLoggedIn = true
    Login->>User: router.replace("/engagements")
```

### 4.7 Context Providers & Custom Hooks

* **`ThemeContext` (`src/context/ThemeContext.tsx`):** Loads cached theme colors from local storage for zero-flicker boot, then fetches `primary_color`, `secondary_color`, `background_color`, `surface_color`, `text_color`, `error_color`, and `border_radius` from the `Engage Settings` DocType.
* **`EngageSettingsContext` (`src/context/EngageSettingsContext.tsx`):** Wraps `useEngageSettings` (`src/hooks/useEngageSettings.ts`) to provide `county_name`, `county_slogan`, `logo`, `watermark_type`, `watermark_text`, `watermark_image_url`, and default `language` across `AppHeader`, `AppFooter`, `engagements/index.tsx`, and `DynamicFormRenderer`.
* **`DialogContext` (`src/context/DialogContext.tsx`):** Provides imperative Promise-based `showMessage()`, `showError()`, `confirm()`, and `prompt()` modals rendered via `DialogModal.tsx`.

---

## Section 5: Expo Configuration and Customization

### 5.1 `app.json` Configuration Breakdown

| Key | Value | Purpose & Impact |
| :--- | :--- | :--- |
| `expo.name` | `"Engage"` | Display name under the home screen icon and web page title. |
| `expo.slug` | `"engage-frontend"` | Expo project URL slug used by EAS and Metro. |
| `expo.version` | `"1.0.0"` | User-facing semantic version string. |
| `expo.scheme` | `"engagefrontend"` | Deep linking URI scheme (`engagefrontend://`). |
| `expo.platforms` | `["ios", "android", "web"]` | Enabled build targets. |
| `expo.android.package` | `"com.wb.engage"` | Android application ID (Google Play unique identifier). |
| `expo.android.versionCode` | `1` | Android internal integer build version. |
| `expo.ios.icon` | `"./assets/expo.icon"` | Layered iOS icon bundle (`assets/expo.icon/icon.json`). |
| `expo.web.output` | `"static"` | Exports static HTML/JS/CSS assets into `dist/` via Metro. |
| `expo.experiments.baseUrl` | `"/citizen"` | Subpath prefix when hosting the web app behind a reverse proxy (e.g., `https://county.go.ke/citizen`). |
| `expo.experiments.typedRoutes` | `true` | Generates strict TypeScript route definitions in `.expo/types/`. |
| `expo.experiments.reactCompiler` | `true` | Enables automatic React 19 memoization via React Compiler. |
| `expo.extra.eas.projectId` | `"74135eed-5102-456a-9b6c-d4189cb3897d"` | Links the codebase to the EAS cloud project. |

### 5.2 Configured Expo Plugins (`app.json`)

* `expo-router`: Enables file-based routing and static web generation.
* `expo-splash-screen`: Configures splash background `#208AEF`, icon `./assets/images/splash-icon.png`, `imageWidth: 76`.
* `expo-sqlite`: Links native SQLite libraries on Android and iOS.
* `expo-localization`: Exposes device locale APIs (`Localization.getLocales()`).
* `expo-secure-store`: Links Android Keystore and iOS Keychain native modules.
* `expo-sharing`: Configures native share sheet / FileProvider intents for PDF sharing.
* `@react-native-community/datetimepicker`: Configures native Android/iOS date & time picker dialogs.

### 5.3 Safe Customization Procedures

#### A. Application Branding & Colors (Runtime via Frappe vs. Fallback Defaults)
* **Backend-Driven (No Rebuild Required):** County administrators update the **Engage Settings** Single DocType in Frappe (`county_name`, `county_slogan`, `logo`, `primary_color`, `secondary_color`, `background_color`, `surface_color`, `text_color`, `error_color`, `border_radius`, `watermark_type`, `watermark_text`). The app refreshes these automatically on boot (`ThemeContext.tsx` and `EngageSettingsContext.tsx`).
* **Hardcoded Fallback Defaults (OTA / Rebuild):** Edit `defaultTheme` in `src/context/ThemeContext.tsx` (lines 18–26) and `Colors` in `src/constants/theme.ts`.

#### B. App Icons, Adaptive Icons, and Splash Screen (Native Rebuild Required)
* **Files:** `assets/images/icon.png`, `assets/images/splash-icon.png`, `assets/images/android-icon-foreground.png`, `assets/images/android-icon-background.png`, `assets/images/android-icon-monochrome.png`, `assets/images/favicon.png`, and `assets/expo.icon/`.
* **Steps:** Replace the PNG files maintaining square dimensions (`1024x1024` recommended for `icon.png`), update `expo-splash-screen` plugin options in `app.json`, and run a native build (`eas build` or `npx expo prebuild --clean`).

#### C. Application Name & Package Identifiers (Native Rebuild Required)
* **Files:** `app.json` (`expo.name`, `expo.android.package`, and add `expo.ios.bundleIdentifier` before iOS builds).
* **Side Effects:** Changing `android.package` or `ios.bundleIdentifier` creates a distinct application identity on app stores and resets local app sandboxes on devices.

#### D. Web Base Path (`/citizen`) (Web Rebuild Required)
* **File:** `app.json` (`expo.experiments.baseUrl`).
* **Impact:** If deploying the web portal at a different subpath (e.g., `/engage` instead of `/citizen`), update `baseUrl` in `app.json`, re-run `npx expo export --platform web`, and ensure your outer reverse proxy strips or routes that prefix to the Nginx container.

---

## Section 6: Dependencies and Package Management

### 6.1 Core Dependency Reference

| Package | Version | Purpose | Where Used | Native Config / Rebuild? |
| :--- | :--- | :--- | :--- | :--- |
| `expo` | `~57.0.33` | Core Expo SDK runtime | Root & all modules | Yes |
| `expo-router` | `~57.0.31` | File-based navigation | `src/app/**` | Yes (plugin in `app.json`) |
| `expo-sqlite` | `~57.0.5` | Native SQLite database | `src/db/storage.native.ts` | Yes (plugin in `app.json`) |
| `expo-secure-store` | `~57.0.3` | Encrypted user session metadata | `src/services/authStorage.ts` | Yes (plugin in `app.json`) |
| `expo-file-system` | Bundled (`expo`) | Offline map tile file storage | `src/utils/tileCache.ts`, `tileDownloader.ts` | Yes (uses new v57 `Directory`/`File` API) |
| `expo-print` / `expo-sharing` | `~57.0.2` / `~57.0.26` | PDF generation & OS sharing | `src/utils/pdfExport.ts` | Yes (`expo-sharing` plugin) |
| `@react-native-async-storage/async-storage` | `2.2.0` | Web local records & server URL | `src/db/storage.web.ts`, `serverConfig.ts` | Yes |
| `@react-native-community/datetimepicker` | `9.1.0` | Native Date/Time pickers | `src/components/form/DateTimeField.tsx` | Yes (plugin in `app.json`) |
| `@react-native-community/netinfo` | `12.0.1` | Connectivity & Wi-Fi state | `syncEngine.ts`, `tileDownloader.ts`, `AppHeader.tsx` | Yes |
| `frappe-js-sdk` | `^1.14.1` | Frappe REST/RPC & Auth client | `src/api/frappeClient.ts` | No (Pure JS + Axios) |
| `axios` | `^1.20.0` | HTTP transport & interceptors | `src/api/frappeClient.ts` | No |
| `i18next` / `react-i18next` | `^26.4.0` / `^17.0.12` | Localization framework | `src/locales/i18n.ts`, all screens | No |
| `react-native-webview` | `13.16.1` | Leaflet maps & signature pad | `GeoLocationField.tsx`, `SignatureField.native.tsx` | Yes |
| `react-native-signature-canvas` | `^5.1.1` | Native signature pad wrapper | `SignatureField.native.tsx` | Depends on `react-native-webview` |
| `react-signature-canvas` | `^1.1.0-alpha.2` | HTML5 canvas signature pad | `SignatureField.web.tsx` | No (Web only) |
| `react-native-reanimated` | `4.5.1` | Native UI animations | `src/components/ui/collapsible.tsx` | Yes (requires `react-native-worklets`) |
| `react-native-render-html` | `^6.3.4` | Installed in `package.json` | Check `HTMLField.tsx` | No |

### 6.2 Package Management Workflows

```bash
# 1. Always install Expo-compatible packages using npx expo install (auto-selects SDK 57 versions)
npx expo install expo-camera

# 2. Check for dependency version mismatches against Expo SDK 57
npx expo install --check

# 3. Automatically fix incompatible Expo package versions
npx expo install --fix

# 4. Run full Expo project health diagnostics
npx expo-doctor
```

---

## Section 7: Environment Variables and Configuration Management

### 7.1 Identified Environment Variables

| Variable Name | Required? | Referenced In | Purpose |
| :--- | :--- | :--- | :--- |
| `EXPO_PUBLIC_FRAPPE_URL` | Optional (Fallback) | `src/api/frappeClient.ts`, `src/utils/serverConfig.ts` | Default fallback Frappe backend URL if AsyncStorage (`@engage_app:frappe_server_url`) has not been configured yet. |
| `NODE_ENV` | Build-time | `deploy/Dockerfile` | Set to `production` during `npx expo export --platform web`. |

### 7.2 `.env.example` Template

```dotenv
# Fallback Frappe backend URL used before runtime configuration via /server-setup
EXPO_PUBLIC_FRAPPE_URL=https://county.example.go.ke
```

### 7.3 Configuring Environment Variables in Local & EAS Builds

* **Local Development:** Place variables in `.env` (already gitignored in `.gitignore`). Restart Metro with `npx expo start -c` after editing `.env` because Expo inlines `EXPO_PUBLIC_*` variables at bundle time.
* **EAS Cloud Builds:** Define environment variables per environment (`development`, `preview`, `production`) via EAS CLI or the Expo Dashboard:

```bash
eas env:create \
  --name EXPO_PUBLIC_FRAPPE_URL \
  --value "https://county.example.go.ke" \
  --environment production \
  --visibility plaintext
```

* **Client-Side Security Rule:** Never prefix private API secrets or database passwords with `EXPO_PUBLIC_`. All `EXPO_PUBLIC_*` values are embedded in plain text inside compiled JS bundles. This app uses session cookies (`useToken: false` in `src/api/frappeClient.ts`) rather than embedded API secrets.

---

## Section 8: API and Backend Integration

### 8.1 Backend Service Overview

* **Service Name:** Headless Frappe Backend (`participatory_backend` custom Frappe app + Frappe Core RPC).
* **Base URL Resolution (`src/utils/serverConfig.ts`):**
  1. Runtime URL saved by user in AsyncStorage under key `@engage_app:frappe_server_url`.
  2. Fallback to `process.env.EXPO_PUBLIC_FRAPPE_URL`.
  3. Fallback to `"http://localhost:8000"` in `getFrappeApp()`.
* **Authentication Mechanism:** Cookie-based Frappe session (`sid`) managed automatically by Axios/fetch cookie jar in `frappe-js-sdk` (`useToken: false`).
* **Timeout & Retry Behavior:**
  * `server-setup.tsx` enforces an explicit `8000ms` (`AbortController`) timeout when pinging `/api/method/ping`.
  * Standard `frappe-js-sdk` / Axios calls do not define a custom timeout in `frappeClient.ts` and rely on OS/browser defaults. Failed form submissions remain stored locally with `is_draft = 1` for retry via `syncEngine`.

### 8.2 Custom `participatory_backend` Endpoints (`src/api/doctype.ts`)

| Client Function | Frappe RPC Method | HTTP | Parameters | Used In |
| :--- | :--- | :--- | :--- | :--- |
| `getDocTypeSchema(doctype)` | `participatory_backend.api.get_doctype` | `GET` | `{ doctype, with_parent: 0 }` | `useFrappeForm.ts`, `LinkField.tsx`, `ChildTableField.tsx`, `useFormulaEvaluator.ts` |
| `saveDoc(doctype, doc)` / `syncDoc()` | `participatory_backend.api.sync_record` | `POST` | `{ doctype, doc }` | `useFrappeForm.ts`, `syncEngine.ts`, `DynamicFormRenderer.tsx` |
| `getDoc(doctype, docname)` | `participatory_backend.api.get_doc` | `GET` | `{ doctype, docname }` | `ThemeContext.tsx`, `api/settings.ts`, `syncEngine.ts`, `reloadLatestDoc.ts`, `fieldValue.ts` |
| `deleteDoc(doctype, docname)` | `participatory_backend.api.delete_doc` *(verify lines 85–115 of `doctype.ts`)* | `POST`/`DELETE` | `{ doctype, docname }` | `useFrappeForm.ts` |
| `getDocValue(doctype, docname, fields)` | `participatory_backend.api.get_doc_value` | `GET` | `{ doctype, fields, filters: [["name", "=", docname]] }` | `src/api/doctype.ts` |
| `getDocList(doctype, fields, ...)` | `participatory_backend.api.get_list` | `GET` | `{ doctype, limit, orderBy, fields, filters, or_filters? }` | `engagements/index.tsx`, `LinkField.tsx` |
| `getEnrichedDocList(doctype, args)` | `participatory_backend.api.get_enriched_docs` | `GET` | `{ doctype, limit, orderBy, filters }` | `document-list.tsx`, `engagements/[id].tsx` |

### 8.3 Frappe Core Endpoints Referenced

* `GET /api/method/ping` (`src/app/server-setup.tsx`) — Server reachability verification.
* `POST /api/method/login` & `GET /api/method/logout` (`frappeApp.auth()` in `AuthContext.tsx`).
* `GET /api/method/frappe.auth.get_logged_user` (`auth.getLoggedInUser()` in `AuthContext.tsx`).
* `GET /api/method/frappe.client.get` (`AuthContext.tsx` to load `User` doc and roles).
* `POST /api/method/frappe.core.doctype.user.user.update_password` (`AuthContext.tsx`).
* `POST /api/method/frappe.core.doctype.user.user.reset_password` (`AuthContext.tsx`).

### 8.4 Representative Request & Response Examples

#### Fetch DocType Schema (`getDocTypeSchema`)

```http
GET /api/method/participatory_backend.api.get_doctype?doctype=Ward%20Public%20Participation&with_parent=0 HTTP/1.1
Host: county.example.go.ke
Accept: application/json
```

```json
{
  "docs": [
    {
      "name": "Ward Public Participation",
      "module": "Participatory Backend",
      "fields": [
        { "fieldname": "full_name", "label": "Full Name", "fieldtype": "Data", "reqd": 1 },
        { "fieldname": "ward", "label": "Ward", "fieldtype": "Link", "options": "Ward" },
        { "fieldname": "rating", "label": "Satisfaction", "fieldtype": "Rating", "options": "5" }
      ]
    }
  ]
}
```

#### Sync / Save Record (`saveDoc`)

```http
POST /api/method/participatory_backend.api.sync_record HTTP/1.1
Host: county.example.go.ke
Content-Type: application/json

{
  "doctype": "Ward Public Participation",
  "doc": {
    "full_name": "Jane Wanjiku",
    "ward": "Central Ward",
    "rating": 0.8
  }
}
```

```json
{
  "message": {
    "success": true,
    "doc": {
      "name": "WPP-2026-00142",
      "doctype": "Ward Public Participation",
      "full_name": "Jane Wanjiku",
      "ward": "Central Ward",
      "rating": 0.8,
      "modified": "2026-11-26 05:00:12.441021"
    }
  }
}
```

### 8.5 Adding a New API Integration

1. Add a typed RPC wrapper in `src/api/doctype.ts` (or a new file `src/api/<domain>.ts`) importing `{ call }` from `@/api/frappeClient`.
2. Always use the `call`, `db`, or `auth` Proxies from `@/api/frappeClient` rather than creating a standalone `axios` instance—this ensures dynamic runtime server URL changes and AsyncStorage hydration work automatically.
3. Map any Frappe exception strings in `src/utils/errorUtils.ts` (`getLocalizedErrorMessage`) so users receive localized EN/SW error messages.

---

## Section 9: Troubleshooting and Debugging Guide

### 9.1 Quick-Reference Troubleshooting Matrix

| Error / Symptom | Likely Cause | Diagnostic Command | Recommended Fix |
| :--- | :--- | :--- | :--- |
| `SQLite` / `SharedArrayBuffer` error on Web | Missing COOP/COEP headers or stale Metro cache | `curl -I http://localhost:8081` | Ensure `metro.config.js` middleware is active and run `npx expo start -c`. |
| App redirects endlessly to `/login` on boot | Dual `useEffect` auth redirect in `src/app/_layout.tsx` (lines 41 & 97) | Inspect `src/app/_layout.tsx` | Remove the duplicate `useEffect` in `TabLayout()` (lines 97–106) where `useAuth()` is called outside `<AuthProvider>`. |
| API requests go to `http://localhost:8000` on Android device | AsyncStorage URL not set or `EXPO_PUBLIC_FRAPPE_URL` unset | Check `getServerUrl()` in `/profile` | Open `/server-setup` in app and save LAN/HTTPS URL (e.g., `http://192.168.1.50:8000`). |
| CORS error on Web (`Access-Control-Allow-Origin`) | Frappe `site_config.json` does not allow the Expo web origin | Inspect browser DevTools Network tab | Add `"allow_cors": "*"` (or frontend domain) to Frappe `sites/<site>/site_config.json` and run `bench restart`. |
| `Java.lang.UnsupportedClassVersionError` during Android build | Wrong JDK version (e.g., JDK 11 or JDK 21 instead of JDK 17) | `java -version` | Set `JAVA_HOME` to OpenJDK 17 (`export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64`). |
| `TimestampMismatchError` when saving an edited record | Server record was modified after local cache was fetched | Inspect `syncEngine.ts` / `ConflictResolverModal` | Use `ConflictResolverModal` to merge/overwrite, or call `reloadLatestDoc()` (`src/utils/reloadLatestDoc.ts`). |
| Web production routes return 404 on page refresh | Reverse proxy missing SPA fallback or `/citizen` `baseUrl` mismatch | `docker logs <container_id>` | Ensure Nginx uses `try_files $uri $uri/ /index.html;` (`deploy/nginx.conf`) and matches `app.json` `baseUrl`. |
| Offline map download fails with "Wi-Fi Connection Required" | Device is on cellular data (`netState.type === "cellular"`) | Check `ALLOWED_UNMETERED_CONNECTION_TYPES` in `tileDownloader.ts` | Connect to Wi-Fi/Ethernet before downloading Kenya basemap tiles (`KENYA_BBOX`). |
| `sum()` or `avg()` formula returns `NaN` or wrong total | Bug in `src/utils/evaluator.ts` lines 107 & 112 (`r[childTableField]` instead of `r[childTargetField]`) | Inspect `src/utils/evaluator.ts` | Fix `Number(r[childTableField] \|\| 0)` to `Number(r[childTargetField] \|\| 0)` (see Section 17). |

### 9.2 Detailed Category Troubleshooting

#### 1. Development & Startup Issues
* **Metro Bundler Cache / Port Conflicts:** If Metro fails with `EADDRINUSE` on port `8081`, kill the existing process (`npx kill-port 8081` or `lsof -ti:8081 | xargs kill -9`) and restart with `npx expo start -c`.
* **Dependency Resolution Failures:** Because `react@19.2.3` and `react-native@0.86.3` are bleeding-edge releases, standard `npm install <pkg>` may fail peer dependency resolution. Always use `npx expo install <pkg>` or inspect conflicts with `npm ls <pkg>`.

#### 2. React Native & Expo Runtime Issues
* **Blank Screen on Boot:** Verify `initStorage()` in `src/db/storage.native.ts` did not fail due to a corrupted `engage.db` file. On Android emulator/device, clear app storage (`adb shell pm clear com.wb.engage`) to recreate `engage.db`.
* **Expo Go Crashes:** `expo-sqlite` (`~57.0.5`) and `react-native-reanimated` (`4.5.1`) require native C++/JSI bindings matching SDK 57. Use a development build (`npx expo run:android`) rather than an outdated Expo Go client.

#### 3. Android & iOS Build Issues
* **Android Cleartext HTTP Blocked:** Android 9+ blocks non-HTTPS `http://` traffic by default in release builds. If testing against an internal `http://10.x.x.x:8000` Frappe server, either terminate TLS with HTTPS/Nginx or add `android:usesCleartextTraffic="true"` via an Expo config plugin.
* **iOS Bundle Identifier Missing:** `app.json` defines `android.package: "com.wb.engage"` but omits `ios.bundleIdentifier`. Before running `eas build --platform ios` or `npx expo run:ios`, add `"bundleIdentifier": "com.wb.engage"` under `expo.ios` in `app.json`.

#### 4. API, Backend & Deployment Issues
* **Session Cookie Not Sent on Mobile/Web:** Ensure Frappe's `site_config.json` has proper `allow_cors` headers and `SameSite` cookie settings if Web frontend and Frappe backend are on different subdomains. Ideally, serve both behind the same Nginx reverse proxy domain (e.g., `/citizen` for Engage Web and `/api` for Frappe).

---

## Section 10: Common Developer Commands and Operations

### 10.1 Local Development & Diagnostics

```bash
# Install exact dependencies from lockfile
npm ci

# Start Expo dev server
npm start

# Start Expo dev server and purge Metro/Babel caches
npx expo start -c

# Start Web dev server
npm run web

# Run ESLint across JS/TS/TSX files
npm run lint

# Auto-fix ESLint issues
npm run lint:fix

# Format codebase with Prettier
npm run format

# Type-check entire TypeScript codebase without emitting files
npx tsc --noEmit

# Validate installed packages against Expo SDK 57
npx expo-doctor
```

### 10.2 Local Native Builds

```bash
# Generate native android/ and ios/ directories from app.json
npx expo prebuild --clean

# Compile and run Android debug build on connected device/emulator
npm run android

# Compile and run iOS debug build on Simulator (macOS)
npm run ios
```

### 10.3 Web Production Export & Docker Operations

```bash
# Export static web bundle into dist/
npx expo export --platform web

# Build production Docker image (run from repository root, passing build arg)
docker build -f deploy/Dockerfile \
  --build-arg EXPO_PUBLIC_FRAPPE_URL_WEB=https://county.example.go.ke \
  -t engage-frontend:latest .

# Run Docker container locally on port 8080
docker run -d -p 8080:80 --name engage-web engage-frontend:latest
```

### 10.4 EAS Cloud Build, Credentials & OTA Updates

```bash
# Log in to Expo / EAS account
eas login

# Build internal testing Android APK (uses eas.json "preview" profile)
eas build --profile preview --platform android

# Build production Android APK (uses eas.json "production" profile with autoIncrement)
eas build --profile production --platform android

# Manage Android keystores & iOS certificates
eas credentials

# Publish Over-The-Air (OTA) JS/asset update to production branch
eas update --branch production --message "Fix formula aggregation and Swahili labels"
```

---

## Section 11: Testing and Quality Assurance

### 11.1 Current Testing Infrastructure Status

* **Automated Unit/Component/E2E Tests:** **Not implemented.** You can implement automated tests using **Jest, React Native Testing Library, Detox, or Maestro test suites**.
* **Artifacts Present:** A spreadsheet `unit-test.xlsx` exists in the repository root (likely manual QA test cases), and static quality checks are configured via ESLint (`eslint.config.js`), Prettier (`.prettierrc`), and TypeScript (`tsconfig.json` with `"strict": true`).

### 11.2 Recommended Testing Strategy Introduction

To establish automated testing aligned with Expo SDK 57:

1. Install `jest-expo` and `@testing-library/react-native`:
   ```bash
   npx expo install jest-expo @testing-library/react-native --dev
   ```
2. Add `"test": "jest"` to `package.json` `scripts`.
3. Prioritize unit tests for pure business logic modules first:
   * `src/utils/evaluator.ts` (`transpilePythonToJS`, `evaluateFormula`, `evaluateFrappeCondition`).
   * `src/utils/linkFieldMeta.ts` (`resolveLinkDisplayMetadata`, `formatLinkRecordForDisplay`).
   * `src/utils/serverConfig.ts` (`normalizeServerUrl`).
   * `src/components/form/DateTimeField.tsx` (`normalizeFrappeTimeString`, regex validators).

### 11.3 Pre-Release QA Checklist

* [ ] **TypeScript & Lint:** `npx tsc --noEmit` and `npm run lint` pass with zero errors.
* [ ] **Server Configuration:** First-boot redirect to `/server-setup` validates unreachable URLs (8s timeout) and persists valid URLs across app restarts.
* [ ] **Guest Citizen Flow:** Unauthenticated user can browse `/engagements`, filter by category, open an engagement form, save a draft offline, and submit when online.
* [ ] **Offline Persistence & Sync:** Airplane mode form entry saves `LOCAL_*` draft to SQLite/AsyncStorage; disabling Airplane mode triggers `syncEngine` and replaces `LOCAL_*` with official Frappe document `name`.
* [ ] **Conflict Resolution:** Editing the same record on Frappe Desk and offline mobile triggers `ConflictResolverModal` upon sync, and all 3 resolution options (`Keep Local`, `Use Server`, `Merge`) succeed.
* [ ] **Dynamic Form Rules:** `depends_on`, `mandatory_depends_on`, `Rating` (0..5 UI $\leftrightarrow$ 0..1 Frappe), `Geolocation`, `Signature`, and `Table` child rows validate and serialize accurately.
* [ ] **Bilingual Switching:** Toggling English (`en`) $\leftrightarrow$ Kiswahili (`sw`) in `AppHeader` and `ProfileScreen` updates all UI labels immediately.
* [ ] **PDF Export:** Generating PDF from `DynamicFormRenderer` opens browser print dialog on Web and native share sheet on Android/iOS.

---

## Section 12: Building and Deployment

### 12.1 Build Types Comparison

| Build / Delivery Type | Command | Native Code Included? | Use Case |
| :--- | :--- | :--- | :--- |
| **Expo Go** | `npx expo start` | No (uses Expo Go binary) | Quick UI prototyping only (limited native support). |
| **Development Build** | `eas build --profile development` / `npx expo run:android` | Yes (Debug + `expo-dev-client`) | Daily engineering, native debugging, SQLite/WebView testing. |
| **Preview Build** | `eas build --profile preview --platform android` | Yes (Release APK, internal dist) | County IT QA testing and sideloading onto field tablets. |
| **Production Build** | `eas build --profile production --platform android` | Yes (Release APK/AAB, `autoIncrement`) | Official store release or signed enterprise APK distribution. |
| **OTA Update** | `eas update --branch production` | No (JS bundle & assets only) | Instant bug fixes and translation updates without store review. |

### 12.2 Android & iOS Deployment via EAS

* **`eas.json` Configuration:**
  * `development`: `developmentClient: true`, `distribution: "internal"`.
  * `preview`: `distribution: "internal"`, `android.buildType: "apk"`.
  * `production`: `autoIncrement: true`, `android.buildType: "apk"` *(Note: For Google Play Store submission, change `android.buildType` to `"app-bundle"` to produce an `.aab` file, as Google Play requires AAB for new apps)*.
* **iOS Prerequisites:** Add `"bundleIdentifier": "com.wb.engage"` to `app.json` under `expo.ios`, configure Apple Developer Team credentials via `eas credentials`, build with `eas build --profile production --platform ios`, and submit to TestFlight / App Store Connect via `eas submit --platform ios`.

### 12.3 Production Web Deployment (Docker + Nginx)

`deploy/Dockerfile` executes a two-stage build:

1. **Builder (`node:24.12-alpine`):** Installs dependencies (`npm ci`), accepts `ARG EXPO_PUBLIC_FRAPPE_URL_WEB`, and runs `npx expo export --platform web` to generate static files in `/app/dist`.
2. **Runner (`nginx:alpine`):** Copies `/app/dist` to `/usr/share/nginx/html` and applies `deploy/nginx.conf`.

> **Important Reverse Proxy Alignment Note:** `app.json` sets `"baseUrl": "/citizen"`, whereas `deploy/nginx.conf` serves `root /usr/share/nginx/html;` at `location /`. When placing this container behind a county edge Nginx proxy (e.g., routing `https://county.go.ke/citizen/` to this container), configure the edge proxy to rewrite/strip `/citizen` (e.g., `proxy_pass http://engage-frontend:80/;` with a trailing slash) so `/citizen/_expo/...` maps cleanly to `/_expo/...` inside the container.

---

## Section 13: Security and Production Readiness

### 13.1 Security Assessment & Findings from Codebase

1. **Client-Side Code Evaluation (`new Function` in `src/utils/evaluator.ts`):**
   * **Observation:** `evaluateFormula()` transpiles Frappe `formula` and `depends_on` strings and executes them via `new Function("getValue", "context", ...)`.
   * **Risk:** While `doc`, `row`, and `parent_doc` are wrapped in `Proxy` objects, JavaScript's `new Function()` executes in the global scope (`globalThis` / `window` is still accessible if a malicious formula string is injected into a compromised Frappe DocType schema).
   * **Mitigation:** Ensure only trusted County System Managers can author DocType formulas in Frappe, and consider replacing `new Function` with an AST-based expression parser (e.g., `jsep` or `expr-eval`).
2. **Session & User Metadata Storage (`src/services/authStorage.ts`):**
   * **Observation:** On iOS/Android, user profile and role data are stored securely in `expo-secure-store`. On Web, `localStorage` is used, and Frappe session cookies (`sid`) govern API authentication.
   * **Mitigation:** Ensure production deployments enforce `HTTPS` so session cookies carry the `Secure` and `HttpOnly` flags from Frappe.
3. **Client-Side RBAC Enforcement (`src/app/engagements/[id].tsx` & `src/hooks/useFrappeForm.ts`):**
   * **Observation:** Role checks (`user?.hasRole?.("System Manager")`) hide UI buttons and prevent client-side deletion calls, which is good UX, **but client-side checks can be bypassed**.
   * **Mitigation:** Verify that all `participatory_backend.api.*` Python endpoints on the Frappe server enforce strict server-side `frappe.has_permission()` and role checks before returning or mutating documents.
4. **Verbose Console Logging in Production:**
   * **Observation:** Multiple files (`_layout.tsx`, `useFrappeForm.ts`, `syncEngine.ts`, `AuthContext.tsx`) log operational details via `console.log` / `console.warn`.
   * **Mitigation:** Configure Babel (`babel-plugin-transform-remove-console`) for `NODE_ENV=production` builds to strip debug logs and avoid leaking record payloads in device logs.
5. **Pre-Release Security Checklist:**
   * Verify `.env` is never committed to version control (confirmed present in `.gitignore`).
   * Enforce `HTTPS` URLs in `normalizeServerUrl()` (`src/utils/serverConfig.ts`) for production builds (currently `normalizeServerUrl` allows explicit `http://` prefixes, which is helpful for LAN testing but should be restricted or warned against in production).

---

## Section 14: Performance Optimization and Maintenance

* **SQLite Batch Transactions (`src/db/storage.native.ts`):** `saveLocalDocList` already uses `db.withTransactionSync` and prepared statements (`db.prepareSync`) for fast bulk writes. Avoid calling `getLocalDocList` inside tight render loops; cache results in component state or TanStack Query.
* **Keystroke Auto-Save Debouncing (`src/hooks/useFrappeForm.ts`):** Currently, `setFieldValue` triggers an asynchronous `updateLocalRecord()` write on **every single keystroke** (`onChangeText`). On large forms with child tables, serializing the entire `formData` JSON on every character typed can cause UI frame drops on low-end Android devices. **Recommendation:** Debounce `updateLocalRecord` inside `setFieldValue` by `300–500ms`.
* **React Compiler (`app.json`):** `experiments.reactCompiler: true` is enabled, automatically memoizing React 19 components. Avoid manual `useMemo`/`useCallback` anti-patterns that mutate refs during render (note: `DynamicFormRenderer.tsx` sets `fieldYPositions.current[...]` inside `onLayout`, which is safe).
* **Offline Tile Storage Limits (`src/utils/tileDownloader.ts`):** Downloading Kenya (`KENYA_BBOX`) up to zoom level 12–15 can download 50,000+ PNG tiles and consume hundreds of megabytes. Users can monitor and clear tile storage in `ProfileScreen` (`src/app/profile.tsx` via `tileCache.ts`).

---

## Section 15: Customization and Extension Cookbook

### 15.1 Adding a New Screen & Navigation Route

1. Create a new file in `src/app/`, e.g., `src/app/analytics.tsx`:

```tsx
// src/app/analytics.tsx
import { ScreenWrapper } from "@/components/ui/ScreenWrapper";
import { AppText } from "@/components/ui/Typography";

export default function AnalyticsScreen() {
  return (
    <ScreenWrapper scrollable>
      <AppText variant="heading">County Participation Analytics</AppText>
    </ScreenWrapper>
  );
}
```

2. Register the screen in `src/app/_layout.tsx` inside `<Stack>`:

```tsx
<Stack.Screen name="analytics" options={{ headerShown: false }} />
```

3. If the screen should be accessible without logging in, add `currentRoute === "analytics"` to `isPublicRoute` in `RootNavigationShell` (`src/app/_layout.tsx`).

### 15.2 Adding a New Frappe Field Type to the Dynamic Form Engine

1. Add the Frappe `fieldtype` string to `DocFieldType` in `src/utils/getTranslatedLabel.ts`.
2. Create the field component in `src/components/form/PhoneField.tsx` using `AppLabel` and `HelperTextErrorView`.
3. Add a `case` branch in `src/components/form/FormFieldRenderer.tsx`:

```tsx
// src/components/form/FormFieldRenderer.tsx
case "Phone":
  return (
    <DataField
      label={labelText}
      value={value}
      onChangeText={(val) => onChange(field.fieldname, val)}
      keyboardType="phone-pad"
      required={field.reqd === 1}
      disabled={disabled}
      error={errorMessage}
    />
  );
```

### 15.3 Adding New Bilingual Translations (EN / SW)

1. Add matching keys to both `src/locales/en.json` and `src/locales/sw.json`:

```json
// src/locales/en.json
{
  "analytics": { "title": "Participation Analytics" }
}

// src/locales/sw.json
{
  "analytics": { "title": "Takwimu za Ushiriki" }
}
```

2. Consume in any component via `const { t } = useTranslation();` $\rightarrow$ `t("analytics.title")`.
3. To override a specific Frappe DocField label locally without editing Frappe, add `"fields.<fieldname>": "Custom Label"` to `en.json` / `sw.json` (`getTranslatedFieldLabel` checks `fields.<fieldname>` first).

---

## Section 16: Maintenance, Version Control, and Release Management

* **Branching Strategy:**
  * `main`: Production-ready branch (triggers `.github/workflows/build-docker-image.yml` on push/PR).
  * `develop`: Integration branch for upcoming sprint features.
  * `feature/<ticket>-<short-desc>` and `fix/<ticket>-<short-desc>`: Short-lived feature/bugfix branches merged via Pull Request.
* **Pre-Merge Code Quality Gates:**
  1. Run `npm run format` (Prettier) and `npm run lint` (ESLint).
  2. Run `npx tsc --noEmit` to verify strict TypeScript compliance.
  3. Test both Web (`npm run web`) and Native (`npm run android` / `ios`) platforms, especially when touching `src/db/` or `src/components/form/SignatureField.*`.
* **Versioning & Release Tagging:**
  * Update `expo.version` in `app.json` and `version` in `package.json` following Semantic Versioning (`MAJOR.MINOR.PATCH`).
  * `eas.json` has `"appVersionSource": "remote"` and `"autoIncrement": true` on the `production` profile, so EAS automatically increments Android `versionCode` and iOS `buildNumber`.
  * Tag releases in Git (`git tag -a v1.1.0 -m "Release v1.1.0"`).
* **Rollback Strategy:**
  * **Web:** Roll back to the previous Docker image tag (`engage-frontend:<previous-timestamp>`) in `docker-compose.yml` and restart Nginx.
  * **Mobile (JS-only changes):** Republish a prior update bundle via `eas update:republish --branch production`.
  * **Mobile (Native changes):** Halt rollout in Google Play Console / App Store Connect and promote the previous binary build.

---

## Section 17: Technical Risks and Recommendations (With Code Patches)

The following findings and code annotations are derived directly from inspecting the source code:

### 17.1 Critical / High Severity Findings

| Severity | Finding & Location | Impact | Recommended Remediation |
| :--- | :--- | :--- | :--- |
| **High** | **Zero Automated Test Coverage** (`package.json`) | Regressions in formula transpilation, Rating scale conversion, or offline sync can reach production undetected. | Add `jest-expo` and `@testing-library/react-native` with unit tests for `evaluator.ts`, `useFrappeForm.ts`, and `syncEngine.ts`. |

#### Code Patch Annotations for High/Critical Bugs

```typescript
// 1. PATCH: src/utils/evaluator.ts (Lines 107 & 112)
// BEFORE (Buggy: indexes row by table name instead of column name):
// const total = rows.reduce((acc, r) => acc + Number(r[childTableField] || 0), 0);

// AFTER (Fixed: indexes row by target column name):
const total = rows.reduce((acc, r) => acc + Number(r[childTargetField] || 0), 0);
```

```typescript
// 2. PATCH: src/hooks/useFrappeForm.ts (Lines 191 & 200)
// BEFORE (Buggy: references browser global FormData class instead of state):
// const isVisible = evaluateFormula(field.depends_on, { doc: FormData });

// AFTER (Fixed: accepts currentData explicitly):
export function validateFormField(
  field: DocFieldSchema,
  val: any,
  currentData: Record<string, any>
): string | null {
  const isVisible = evaluateFormula(field.depends_on, { doc: currentData });
  // ...
}
```

```json
// 3. PATCH: app.json (Under "expo.ios")
"ios": {
  "bundleIdentifier": "com.wb.engage",
  "icon": "./assets/expo.icon"
}
```

### 17.2 Medium / Low Severity Findings

| Severity | Finding & Location | Impact | Recommended Remediation |
| :--- | :--- | :--- | :--- |
| **Medium** | **Web `baseUrl: "/citizen"` vs `deploy/nginx.conf` Root Mismatch** (`app.json` line 39 vs `deploy/nginx.conf`) | Direct container access without an outer path-rewriting proxy may fail to resolve `/citizen` routes. | Document edge proxy path stripping in deployment runbooks or align `location /citizen/` in `deploy/nginx.conf`. Ignore this since we are using edge-proxy configuration. |
| **Medium** | **Duplicate Legacy Files & Configs** (`syncEngine_OLD.ts`, `evaluator_v0.ts`, `.eslintrc.js` + `eslint.config.js`) | Confuses new developers onboarding onto the codebase and creates ambiguity around active linter/bundler rules. | Archive or delete `*_OLD.ts`, `*_v0.ts`, `*_old.tsx`, and consolidate ESLint into `eslint.config.js`. |

---

## Section 18: Developer Quick Reference

### 18.1 Essential Project Coordinates

* **App Name / Package:** `Engage` (`engage-frontend` / `com.wb.engage`)
* **SDK Versions:** Expo `~57.0.33` | React Native `0.86.3` | React `19.2.3` | TypeScript `~6.0.3`
* **Key Config Files:** `app.json`, `eas.json`, `metro.config.js`, `tsconfig.json`, `deploy/Dockerfile`, `deploy/nginx.conf`
* **Core Entry & Routing:** `src/app/_layout.tsx`, `src/app/index.tsx`, `src/app/engagements/index.tsx`
* **API & Backend Client:** `src/api/frappeClient.ts`, `src/api/doctype.ts`, `src/utils/serverConfig.ts`
* **Offline Storage & Sync:** `src/db/storage.native.ts`, `src/db/storage.web.ts`, `src/services/syncEngine.ts`
* **Dynamic Form & Formula Engine:** `src/hooks/useFrappeForm.ts`, `src/components/DynamicFormRenderer.tsx`, `src/utils/evaluator.ts`

### 18.2 Essential Command Cheat Sheet

| Task | Command |
| :--- | :--- |
| Install dependencies | `npm ci` |
| Start dev server (clean cache) | `npx expo start -c` |
| Run Web locally | `npm run web` |
| Run Android locally | `npm run android` |
| Run iOS locally (macOS) | `npm run ios` |
| Lint & Type-check | `npm run lint && npx tsc --noEmit` |
| Check Expo SDK compatibility | `npx expo-doctor` |
| Export production Web bundle | `npx expo export --platform web` |
| Build Android Preview APK | `eas build --profile preview --platform android` |
| Publish OTA JS Update | `eas update --branch production --message "<description>"` |

### 18.3 New Developer Onboarding Checklist

* [ ] **1. Install Prerequisites:** Install Node.js 20+ LTS (or 24.x), OpenJDK 17, Android Studio (with Android SDK), and `npm install -g eas-cli`.
* [ ] **2. Clone & Install:** Run `git clone <repo-url> && cd engage-frontend && npm ci`.
* [ ] **3. Configure Environment:** Copy `cp .env.sample .env` and set `EXPO_PUBLIC_FRAPPE_URL` to your local/staging Frappe bench URL.
* [ ] **4. Verify Health:** Run `npx expo-doctor` and `npx tsc --noEmit` to confirm environment integrity.
* [ ] **5. Launch Locally:** Start with `npx expo start -c`, press `w` for Web or `a` for Android Emulator, complete `/server-setup` if prompted, and verify connectivity to `participatory_backend`.

---

## Section 19: Remote Server Site & Database Migration Runbook

### 19.1 Migration Architecture & Pre-Flight Checklist

When migrating an existing county Frappe site (e.g., `nyeri.site`) from a legacy/remote Frappe server (bare-metal or Docker) into the multi-site Docker stack, **both** the MariaDB database and the site's filesystem (`public/files`, `private/files`, and `site_config.json`) must be migrated together, and the `encryption_key` from the source `common_site_config.json` must be synchronized to prevent password/OAuth decryption failures.

#### Pre-Flight Requirements
* **SSH Access:** SSH key or password access from the target Docker host to the remote source server (`<REMOTE_USER>@<REMOTE_HOST>`).
* **Disk Space:** Verify free disk space on both servers (`df -h`) is at least `2.5x` the size of the compressed database dump and uploaded files.
* **Target Stack Running:** Ensure the target Docker containers (`db`, `frappe`, `redis-cache`, `redis-queue`) have been initialized at least once (`docker compose -f docker-compose.engage.yml up -d`) so the `sites-data` Docker volume exists.
* **Maintenance Window:** Enable maintenance mode on the source site before taking the final backup so no citizen submissions occur mid-transfer:
  ```bash
  # On remote source server (bare-metal bench)
  bench --site nyeri.site set-maintenance-mode on
  ```

---

### 19.2 Step 1: Create Backup & Locate Files on the Remote Source Server

Log into the remote source server (or run via SSH) to generate a consistent database dump and confirm the paths of `public/files`, `private/files`, and `common_site_config.json`.

#### Scenario A: Remote Source Server is a Bare-Metal Frappe Bench
```bash
ssh <REMOTE_USER>@<REMOTE_HOST>

cd /home/frappe/frappe-bench

# 1. Generate a timestamped backup (database + public/private files)
bench --site nyeri.site backup --with-files

# 2. Inspect generated backup artifacts
ls -lh sites/nyeri.site/private/backups/
# Output includes:
#   <TIMESTAMP>-nyeri_site-database.sql.gz
#   <TIMESTAMP>-nyeri_site-files.tar
#   <TIMESTAMP>-nyeri_site-private-files.tar
#   <TIMESTAMP>-nyeri_site-site_config_backup.json
```

#### Scenario B: Remote Source Server is an Existing Docker Stack
```bash
ssh <REMOTE_USER>@<REMOTE_HOST>

# 1. Trigger bench backup inside the remote Frappe container
docker exec -it <remote_frappe_container> \
  bench --site nyeri.site backup --with-files

# 2. Identify the host mountpoint of the remote sites Docker volume
docker volume inspect <remote_sites_volume_name> --format '{{ .Mountpoint }}'
# Example output: /var/lib/docker/volumes/legacy_sites-data/_data
```

---

### 19.3 Step 2: Transfer Site Files & Backups via `rsync`

Run `rsync` from the **target Docker host** to securely pull the site directory, backup archives, and `common_site_config.json` over SSH. Using `-avzP` preserves permissions/timestamps, compresses data over the wire, shows progress, and allows resuming interrupted transfers.

#### 1. Create a Staging Directory & Resolve the Target Volume Path
```bash
# On the target Docker host
mkdir -p /opt/engage-migration/nyeri.site

# Dynamically resolve the target sites-data Docker volume mountpoint
TARGET_SITES_DIR=$(docker volume inspect \
  $(docker volume ls -q | grep -E "sites-data" | head -n 1) \
  --format '{{ .Mountpoint }}')

echo "Target sites volume directory: $TARGET_SITES_DIR"
```

#### 2. Transfer Backup Archives & Live Site Files Using `rsync`
```bash
# A. Pull the backup archives (database SQL.gz + tarballs) into staging
rsync -avzP -e "ssh -p 22" \
  <REMOTE_USER>@<REMOTE_HOST>:/home/frappe/frappe-bench/sites/nyeri.site/private/backups/ \
  /opt/engage-migration/nyeri.site/backups/

# B. Pull the full site folder (public/files, private/files, site_config.json)
# Note: Trailing slashes ensure directory contents are synced cleanly without nesting
rsync -avzP --delete \
  --exclude 'locks/*' \
  --exclude 'logs/*' \
  -e "ssh -p 22" \
  <REMOTE_USER>@<REMOTE_HOST>:/home/frappe/frappe-bench/sites/nyeri.site/ \
  /opt/engage-migration/nyeri.site/site_files/

# C. Pull the remote common_site_config.json (needed for encryption_key sync)
rsync -avzP -e "ssh -p 22" \
  <REMOTE_USER>@<REMOTE_HOST>:/home/frappe/frappe-bench/sites/common_site_config.json \
  /opt/engage-migration/nyeri.site/remote_common_site_config.json
```

> **DevOps Tip (Non-Standard SSH Port or Identity Key):** If the remote server uses a custom SSH port (e.g., `2222`) and PEM key, replace `-e "ssh -p 22"` with `-e "ssh -p 2222 -i ~/.ssh/county_migration_key"`.

---

### 19.4 Step 3: Restore Files & Synchronize `encryption_key` into Docker Volume

#### 1. Copy Site Files into the Target Docker Volume & Fix Ownership
Frappe runs inside the container as UID `1000` (`frappe:frappe`). Incorrect file ownership causes `PermissionError` when users upload attachments or when `bench migrate` writes logs.

```bash
# Copy staged site directory into the target Docker sites volume
sudo cp -a /opt/engage-migration/nyeri.site/site_files/. \
  "$TARGET_SITES_DIR/nyeri.site/"

# Enforce frappe user ownership (UID 1000:GID 1000) across the restored site
sudo chown -R 1000:1000 "$TARGET_SITES_DIR/nyeri.site"
```

#### 2. Synchronize `encryption_key` from Remote `common_site_config.json`
Frappe encrypts `Password` fields, API secrets, and OAuth tokens in MariaDB using the `encryption_key` stored in `common_site_config.json`. Copy the key from the source server into the target `common_site_config.json`:

```bash
sudo python3 -c "
import json

src_path = '/opt/engage-migration/nyeri.site/remote_common_site_config.json'
tgt_path = '$TARGET_SITES_DIR/common_site_config.json'

with open(src_path, 'r') as f:
    src = json.load(f)
with open(tgt_path, 'r') as f:
    tgt = json.load(f)

if 'encryption_key' in src:
    tgt['encryption_key'] = src['encryption_key']
    with open(tgt_path, 'w') as f:
        json.dump(tgt, f, indent=4)
    print('Successfully synchronized encryption_key into target common_site_config.json.')
else:
    print('Warning: No encryption_key found in remote common_site_config.json.')
"
```

---

### 19.5 Step 4: Restore the MariaDB Database

Extract the database name (`db_name`) and credentials from the restored `site_config.json`, then restore the `.sql.gz` dump into the target `db` container (`mariadb:10.6`, configured with `--max-allowed-packet=512M`).

#### Method A: Direct MariaDB Restoration via `gunzip` & `docker compose exec` (Recommended for Large Databases)
```bash
# 1. Read the database name from the restored site_config.json
DB_NAME=$(sudo python3 -c "import json; print(json.load(open('$TARGET_SITES_DIR/nyeri.site/site_config.json'))['db_name'])")
DB_PASS=$(sudo python3 -c "import json; print(json.load(open('$TARGET_SITES_DIR/nyeri.site/site_config.json'))['db_password'])")

echo "Restoring database: $DB_NAME"

# 2. Drop/recreate database and grant permissions to the site's MariaDB user
docker compose -f docker-compose.engage.yml exec -T db \
  mysql -u root -p"${DB_ROOT_PASSWORD}" -e "
    DROP DATABASE IF EXISTS \`${DB_NAME}\`;
    CREATE DATABASE \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE USER IF NOT EXISTS '${DB_NAME}'@'%' IDENTIFIED BY '${DB_PASS}';
    ALTER USER '${DB_NAME}'@'%' IDENTIFIED BY '${DB_PASS}';
    GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_NAME}'@'%';
    FLUSH PRIVILEGES;
  "

# 3. Stream the compressed SQL backup directly into MariaDB
BACKUP_SQL_GZ=$(ls -t /opt/engage-migration/nyeri.site/backups/*-nyeri_site-database.sql.gz | head -n 1)

gunzip -c "$BACKUP_SQL_GZ" | \
  docker compose -f docker-compose.engage.yml exec -T db \
  mysql -u root -p"${DB_ROOT_PASSWORD}" "$DB_NAME"

echo "Database $DB_NAME restored successfully."
```

#### Method B: Using `bench --site <site> restore` Inside the Frappe Container
Alternatively, if you have the database SQL dump and file tarballs inside the container's `sites/nyeri.site/private/backups/` directory, you can use Frappe's native `bench restore` command:

```bash
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site restore \
  sites/nyeri.site/private/backups/<TIMESTAMP>-nyeri_site-database.sql.gz \
  --with-public-files sites/nyeri.site/private/backups/<TIMESTAMP>-nyeri_site-files.tar \
  --with-private-files sites/nyeri.site/private/backups/<TIMESTAMP>-nyeri_site-private-files.tar \
  --mariadb-root-password "${DB_ROOT_PASSWORD}"
```

Then run

```bash
bench --site frontend.site restore --db-root-username root --db-root-password admin --with-public-files sites/frontend.site/backups/20261126_161937-taita_site-files.tar --with-private-files sites/frontend.site/backups/20261126_161937-taita_site-private-files.tar sites/frontend.site/backups/20261126_161937-taita_site-database.sql.gz && bench --site frontend.site set-config encryption_key "3ebFAc1KilGaIUZG717nbQAS2IOAG-KrOBKj5JVlMgM=" && bench --site frontend.site migrate && bench --site frontend.site clear-cache && bench --site frontend.site clear-website-cache

bench --site nyeri.site restore --db-root-username "${DB_ROOT_PASSWORD}" --db-root-password "${DB_ROOT_USER}" --with-private-files sites/nyeri.site/backups/<TIMESTAMP>-nyeri_site-private-files.tar sites/nyeri.site/backups/<TIMESTAMP>-nyeri_site-database.sql.gz && bench --site nyeri.site set-config encryption_key "${OLD_SITE_ENCRYPTION_KEY}"" && bench --site nyeri.site migrate && bench --site nyeri.site clear-cache && bench --site nyeri.site clear-website-cache
```

---

### 19.6 Step 5: Post-Migration Frappe Bench & Proxy Verification

Once files and database records are in place, run schema migrations, rebuild assets, clear caches, and verify connectivity through `edge-proxy`.

```bash
# 1. Ensure site-level CORS and DB host configs are properly set
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site set-config allow_cors "*"

# 2. Run Frappe database migrations (applies any newer participatory_backend/gis patches)
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site migrate

# 3. Rebuild frontend assets & clear Redis/website caches
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench build --app participatory_backend
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site clear-cache
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site clear-website-cache

# 4. Disable maintenance mode so the site serves traffic
docker compose -f docker-compose.engage.yml exec -T frappe \
  bench --site nyeri.site set-maintenance-mode off

# 5. Restart Frappe and Edge Proxy containers
docker compose -f docker-compose.engage.yml restart frappe edge-proxy
```

#### Verification Checklist
1. **API Ping & Site Resolution:**
   ```bash
   curl -i http://localhost:8001/api/method/ping
   # Expected: HTTP/1.1 200 OK {"message":"pong"}
   ```
2. **Public Engagement Data & Uploaded Files:**
   ```bash
   curl -s "http://localhost:8001/api/method/participatory_backend.api.get_list?doctype=Engage%20Settings" | head -c 300
   ```
   Verify that county logos and uploaded attachment URLs (`/files/...`) load without `404` or `403` errors.
3. **Clean Up Staging Directory:** Once verified in production, securely remove temporary SQL dumps from `/opt/engage-migration/` to protect citizen PII and free disk space:
   ```bash
   rm -rf /opt/engage-migration/nyeri.site
   ```