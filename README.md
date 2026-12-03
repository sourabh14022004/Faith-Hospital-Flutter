# Faith Hospital App (`faith_hospital_app`)

A Flutter patient application for **Faith Hospital & Institute of Medical Sciences, Dimapur** (`com.faithhospital.faith_hospital_app`), backed by Firebase (Authentication, Cloud Firestore, Cloud Storage, and Cloud Functions v2) and Razorpay payments.

This document covers both how to build/run the project and the **engineering decisions, caching architecture, startup optimizations, and UI performance techniques** built into the application.

---

## Table of Contents

- [Architecture & Tech Stack](#architecture--tech-stack)
- [Engineering Decisions & Performance Optimizations](#engineering-decisions--performance-optimizations)
  - [1. Fast App Startup & Zero-Delay Routing](#1-fast-app-startup--zero-delay-routing)
  - [2. Four-Tier Caching & Persistence Strategy](#2-four-tier-caching--persistence-strategy)
  - [3. Catalog Pagination, Background Warming & Predictive Precaching](#3-catalog-pagination-background-warming--predictive-precaching)
  - [4. Image Memory & Bandwidth Optimization](#4-image-memory--bandwidth-optimization)
  - [5. UI & Rendering Optimizations](#5-ui--rendering-optimizations)
  - [6. State Management & Optimistic Updates](#6-state-management--optimistic-updates)
  - [7. Payment Security & Transactional Integrity](#7-payment-security--transactional-integrity)
  - [8. Testability & Dependency Injection](#8-testability--dependency-injection)
- [Design Trade-offs & Production Roadmap](#design-trade-offs--production-roadmap)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Build & Verification](#build--verification)
- [Cloud Functions (Razorpay Capture)](#cloud-functions-razorpay-capture)
- [Project Structure](#project-structure)

---

## Architecture & Tech Stack

- **Frontend**: Flutter (Dart `^3.14.0`) with `provider` (`MultiProvider` + `ChangeNotifierProxyProvider`) for state management.
- **Navigation**: Root stack (`Splash`, `App Intro`, `Login`, `Register`, `Forgot Password`, `Tabs`) + 5-tab `IndexedStack` with per-tab nested `Navigator`s (`MainTabsScreen`).
- **Backend & Storage**:
  - **Firebase Auth** (email/password + ID token verification for backend calls)
  - **Cloud Firestore** (cache-first reads, transactional order counters)
  - **Firebase Storage** (passport photos and prescription uploads)
  - **Firebase Cloud Functions v2 (Node.js 22)** for server-side Razorpay payment capture
- **Local Persistence & Caching**: `shared_preferences`, Firestore offline cache, `cached_network_image`, and in-memory TTL caches.
- **Payments**: `razorpay_flutter` client checkout paired with authenticated Cloud Function capture.

---

## Engineering Decisions & Performance Optimizations

### 1. Fast App Startup & Zero-Delay Routing

- **No Artificial Splash Delay (`lib/screens/auth/splash_screen.dart`)**: Instead of a fixed `Future.delayed` timer, `SplashScreen` schedules `_checkLogin()` in `WidgetsBinding.instance.addPostFrameCallback`. It reads the serialized session from `SharedPreferences` via `AuthProvider.loadFromStorage()` and immediately routes to `MainTabsScreen` (if signed in or guest) or `AppIntroScreen`.
- **Non-Blocking Critical Asset Precaching (`SplashScreen._precacheCriticalAssets`)**: 19 high-frequency local assets (brand header `banner_colored.png`, active/inactive bottom-tab icons, and home service grid icons) are warmed via `precacheImage` on the first frame without blocking navigation.
- **Lazy Tab Instantiation (`lib/navigation/main_tabs_screen.dart`)**: `MainTabsScreen` tracks `_initializedTabs` starting with `{0}` (Home only). Tabs `1–4` (`Orders`, `Doctors`, `Events`, `Settings`) render `SizedBox.shrink()` until the user first taps them, avoiding eager Firestore queries and widget-tree inflation at launch.
- **Parallel Home Hydration (`lib/screens/home/home_screen.dart`)**: `_loadHomeData()` batches `auth.refreshUserFromFirestore()`, `fetchActiveBanners()`, and `checkForceUpdate()` in a single `Future.wait` call so home screen data resolves concurrently.

### 2. Four-Tier Caching & Persistence Strategy

The app uses a layered caching pipeline to minimize network latency, reduce Firestore read costs, and keep the UI responsive on slow or intermittent mobile connections:

1. **Tier 1 — In-Memory TTL Cache (`lib/services/firebase_service.dart`)**:
   - `FirebaseService` maintains static `_CacheEntry<T>` entries with a **5-minute TTL** (`_cacheTtl = Duration(minutes: 5)`) for `banners`, `medicine_categories`, `doctors`, `visiting_consultants`, `medicines`, `test` (MRI/lab tests), and `helplines`.
   - Switching tabs or revisiting screens within 5 minutes returns sorted, mapped model lists immediately with zero Firestore reads.
2. **Tier 2 — Firestore Cache-First Reads (`FirebaseService._getCacheFirst`)**:
   - When the in-memory TTL expires (or on a fresh launch), `_getCacheFirst` queries Firestore with `Source.cache` first. If cached documents are present, it returns them immediately; only on a cache miss or explicit `forceRefresh: true` (pull-to-refresh) does it hit `Source.serverAndCache`.
3. **Tier 3 — Local Session & Cart Persistence (`lib/services/storage_service.dart`)**:
   - `StorageService` persists the active `UserModel` (including profile fields, delivery address, and shopping cart) as JSON in `SharedPreferences` under the `userData` key.
   - Cold starts hydrate user and cart state locally before any network round-trip completes.
4. **Tier 4 — Disk & Memory Image Caching (`lib/widgets/cached_image_box.dart`)**:
   - Remote images flow through `CachedNetworkImage` with disk caching capped at `maxWidthDiskCache: 1800` and bounded in-memory decoding.

### 3. Catalog Pagination, Background Warming & Predictive Precaching

In `lib/screens/home/medicines_screen.dart`, the pharmacy catalog is engineered for both **fast initial paint** and **instantaneous filtering**:

- **Paginated First Paint**: Initial load fetches only **20 medicines** (`fetchMedicinesPage(limit: 20)`) in parallel with category clusters (`fetchMedicineCategoryClusters`), keeping first-frame time low.
- **Background Full-Catalog Warming**: Immediately after rendering the first page, `_warmCatalogInBackground()` silently fetches the full medicine catalog into `_fullCatalogCache`. Once warmed, `_applyCategoryFilter()` and search queries execute **in memory** with zero network delay and without hitting Firestore's 10-item `whereIn` query limit.
- **Infinite Scroll Pre-fetching**: `_onScroll()` triggers `_loadMore()` **250px before** reaching `maxScrollExtent` so the next page arrives before the user hits the bottom.
- **Speculative Category Precaching**: Inside the category filter bottom sheet, tapping a category checkbox immediately precaches the first 12 product thumbnails for that category (`_precacheMedicineImages`) *before* the user even taps **Apply**.

### 4. Image Memory & Bandwidth Optimization

- **DPR-Scaled Memory Cache (`lib/widgets/cached_image_box.dart`)**: `CachedImageBox` computes `memCacheWidth` (and `cacheWidth` for local assets) from the widget's logical width multiplied by `MediaQuery.devicePixelRatioOf(context)`, clamped between `32` and `1200` pixels. Similarly, `MedicinesScreen._precacheMedicineImages` wraps `CachedNetworkImageProvider` in `ResizeImage.resizeIfNeeded(memW, null, ...)` sized to the 3-column grid tile width. This prevents high-resolution product/doctor photos from consuming excessive RAM or causing raster jank.
- **Instant Local Placeholders (`placeholderAsset`)**: Diagnostic facility cards (`AppData.diagnosticFacilities`) and fallback surfaces render bundled local assets immediately while network images fade in (`fadeInDuration: 250ms`), eliminating blank loading boxes.
- **Zero-Delay Prescription & Product Previews**:
  - `PrescriptionsScreen` precaches all user prescription photos upon list load and opens the full-screen `InteractiveViewer` dialog with `fadeInDuration: Duration.zero` so tapping **View Image** displays the prescription immediately.
  - `ProductDetailsScreen` and `FacilitiesScreen` precache carousel/facility images in `didChangeDependencies()`.

### 5. UI & Rendering Optimizations

- **Sliver Architecture with Pinned Search & Filter Headers (`lib/widgets/pinned_header_delegate.dart`)**: `DoctorsScreen` and `MedicinesScreen` use `CustomScrollView` + `SliverPersistentHeader(pinned: true)` + `SliverList.builder` / `SliverGrid.builder`. The greeting banner scrolls out of view while the search bar and filter pills/chips stay pinned at the top, gaining subtle elevation (`overlapsContent ? 2 : 0`) only when content scrolls underneath.
- **Skeleton Loading Placeholders (`lib/screens/home/medicines_screen.dart`)**: `MedicinesScreen` renders a 3-column grid of `_MedicineSkeletonCard` placeholders during initial load (9 cards) and trailing pagination (`_loadingMore` adds 3 skeleton cards) instead of blocking the entire screen with a spinner.
- **State-Preserving Nested Navigation (`MainTabsScreen`)**: Using `IndexedStack` with per-tab `Navigator` keys (`_navKeys`) preserves scroll positions, search text, and sub-routes when switching tabs. `PopScope` handles Android back navigation cleanly: popping nested routes first, returning to the Home tab from other tabs, and exiting only from the Home root. Tapping the already-active tab pops its stack to the root route.
- **Smooth Micro-Interactions**:
  - `AnimatedContainer` (160ms on bottom-tab pills, 200ms on banner carousel dots) for lightweight state transitions.
  - `HomeScreen` uses a `PageController(viewportFraction: 0.92)` auto-scrolling carousel (`Curves.easeInOutCubic`) for a peek-next-slide layout.
- **Client-Side Receipt Rendering (`lib/screens/orders/orders_screen.dart`)**: Order receipts are captured directly from a `RepaintBoundary` (`toImage(pixelRatio: 2.5)`) to a temporary PNG and shared via `share_plus`, avoiding server-side PDF generation latency.

### 6. State Management & Optimistic Updates

- **Optimistic Profile & Cart Writes (`lib/services/auth_provider.dart`, `lib/services/cart_provider.dart`)**:
  - `AuthProvider.updateUserFields()` merges updated fields into `_user`, calls `notifyListeners()` immediately, writes to `SharedPreferences`, and then syncs to Firestore (skipping Firestore writes for guest users).
  - `CartProvider` is wired via `ChangeNotifierProxyProvider<AuthProvider, CartProvider>` so cart mutations update UI state immediately and persist atomically to `users/{docID}.cart`.
- **Frictionless Guest Mode**: Users can tap **Skip Login** on `AppIntroScreen` to browse doctors, medicines, MRI tests, facilities, and ambulance info immediately as a `UserModel.guest()`, while `LoginRequiredModal` gates account-specific actions (profile, prescriptions, cart, and checkout).

### 7. Payment Security & Transactional Integrity

- **Server-Side Razorpay Capture (`functions/index.js`, `functions/razorpayCapture.js`, `lib/services/razorpay_service.dart`)**:
  - `RAZORPAY_KEY_SECRET` is stored in Firebase Secret Manager and never shipped in the mobile binary.
  - After client-side Razorpay checkout returns a `paymentId`, `RazorpayService.capturePayment()` sends the user's Firebase ID token (`Authorization: Bearer <idToken>`) to the `captureRazorpayPayment` Cloud Function v2.
  - The Cloud Function verifies the Firebase token via `admin.auth().verifyIdToken()`, calls Razorpay's `/v1/payments/{id}/capture` endpoint, and treats `"already been captured"` responses idempotently as success.
- **Transactional Order IDs (`FirebaseService.getNextOrderId`)**: Medicine order numbers are generated inside a Firestore `runTransaction` against `counters/orderID`, preventing duplicate IDs under concurrent checkouts.
- **Remote Force-Update Gate (`FirebaseService.checkForceUpdate`)**: Compares `AppData.currentVersionCode` against Firestore's `version` collection (`os == 'Android'`, `priority == 'HIGH'`) to prompt mandatory updates when required.

### 8. Testability & Dependency Injection

Core services (`FirebaseService`, `StorageService`, `AuthProvider`, `RazorpayService`) and the Cloud Function handler (`handleCaptureRequest` in `functions/razorpayCapture.js`) accept optional injected dependencies (`auth`, `db`, `storage`, `httpClient`, `idTokenProvider`, `fetchFn`, `verifyIdToken`), enabling isolated Flutter widget tests and Node.js unit tests without live Firebase or Razorpay calls.

---

## Design Trade-offs & Production Roadmap

- **In-Memory Catalog Warming vs. Server-Side Search**: Warming the full `medicines` collection in `_fullCatalogCache` gives instant client-side search and multi-category filtering without Firestore's 10-item `whereIn` limit, which is ideal for a hospital pharmacy catalog. At 10,000+ SKUs, this would transition to server-side search (e.g., Algolia or Typesense) paired with explicit static-cache eviction on logout.
- **Release Signing Configuration**: `android/app/build.gradle.kts` currently uses debug signing for `release` builds so local `flutter run --release` works out of the box; production Play Store distribution requires configuring a dedicated release keystore via `signingConfigs`.
- **Observability & Telemetry**: Adding Firebase Crashlytics and Performance Monitoring would provide real-world frame-timing, cold-start, and network-latency telemetry in production.

---

## Prerequisites

- **Flutter SDK** (Dart `^3.14.0`)
- **Android Studio / Xcode** with an Android device/emulator (API 24+, `minSdk = maxOf(flutter.minSdkVersion, 24)`) or iOS simulator
- **Node.js 22** & **Firebase CLI** (for Cloud Functions)

---

## Getting Started

1. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure Firebase**
   - Ensure `android/app/google-services.json` and `lib/firebase_options.dart` match your Firebase project.

3. **Run the app**
   ```bash
   flutter run
   ```

---

## Build & Verification

- **Static analysis**:
  ```bash
  flutter analyze
  ```
- **Unit & widget tests**:
  ```bash
  flutter test
  ```
- **Build APK**:
  ```bash
  flutter build apk --debug
  flutter build apk --release
  ```

---

## Cloud Functions (Razorpay Capture)

Payment capture runs through Firebase Cloud Functions (`functions/index.js`, `functions/razorpayCapture.js`) so the Razorpay secret key is kept server-side.

```bash
cd functions
npm install
npm test
```

To deploy:
```bash
firebase functions:secrets:set RAZORPAY_KEY_SECRET
firebase deploy --only functions
```

---

## Project Structure

- `lib/main.dart` — App entry point, Firebase initialization, and `MultiProvider` setup
- `lib/core/` — Theme colors (`app_colors.dart`, `app_theme.dart`) and static datasets/config (`app_data.dart`)
- `lib/models/` — Data models (`UserModel`, `DoctorModel`, `MedicineModel`, `CartItem`, `MriTestModel`, `AppointmentOrderModel`, `MedicineOrderModel`, `EventModel`, `NoticeModel`, `PrescriptionModel`, `HelpdeskModel`, `HelplineModel`)
- `lib/services/` — `AuthProvider`, `CartProvider`, `FirebaseService`, `RazorpayService`, `StorageService`
- `lib/navigation/` — Root route constants, `TabsController` (`app_router.dart`), and 5-tab nested navigator (`main_tabs_screen.dart`)
- `lib/screens/` — Auth, Home, Appointments, Orders, Events, and Account screens
- `lib/widgets/` — Shared header, toast, loader overlay, login prompt, cached image box, pinned header delegate, greeting banner, and calendar picker
- `functions/` — Firebase Cloud Functions, Razorpay capture logic, seed scripts (`seed_helplines.js`, `seed_lab_tests.js`), and Node tests (`test/capture.test.js`)
- `assets/images/` & `assets/fonts/` — Bundled images, facility placeholders, GIFs, and `Lato` / `Poppins` fonts
