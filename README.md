# Faith Hospital App (`faith_hospital_app`)

A Flutter patient application for **Faith Hospital & Institute of Medical Sciences, Dimapur**, backed by Firebase (Authentication, Cloud Firestore, Cloud Storage, and Cloud Functions) and Razorpay payments.

## Prerequisites

- **Flutter SDK** (Dart `^3.14.0`)
- **Android Studio / Xcode** with an Android device/emulator (API 24+) or iOS simulator
- **Node.js 22** & **Firebase CLI** (for Cloud Functions)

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

## Project Structure

- `lib/main.dart` — App entry point, Firebase initialization, and `MultiProvider` setup
- `lib/core/` — Theme colors (`app_colors.dart`, `app_theme.dart`) and static datasets/config (`app_data.dart`)
- `lib/models/` — Data models (`UserModel`, `DoctorModel`, `MedicineModel`, `CartItem`, `MriTestModel`, `AppointmentOrderModel`, `MedicineOrderModel`, `EventModel`, `NoticeModel`, `PrescriptionModel`, `HelpdeskModel`)
- `lib/services/` — `AuthProvider`, `CartProvider`, `FirebaseService`, `RazorpayService`, `StorageService`
- `lib/navigation/` — Root route constants (`app_router.dart`) and 5-tab nested navigator (`main_tabs_screen.dart`)
- `lib/screens/` — Auth, Home, Appointments, Orders, Events, and Account screens
- `lib/widgets/` — Shared header, toast, loader overlay, login prompt, cached image box, and calendar picker
- `functions/` — Firebase Cloud Functions, Razorpay capture logic, seed scripts, and Node tests
- `assets/images/` & `assets/fonts/` — Bundled images, GIFs, and `Lato` / `Poppins` fonts
