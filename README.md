# Faith Hospital App (`faith_hospital_app`)

Flutter clone of the Faith Hospital & Institute of Medical Sciences Android app (`com.faithhospital.faith_hospital_app`), connected to the `faith-hospital-nagaland` Firebase project.

## Prerequisites

- **Flutter SDK**: `3.50.1` (Dart `^3.14.0`) — located on this machine at `C:\Users\sorx\develop\flutter\bin\flutter.bat`
- **Android**: Physical Android device with **USB Debugging** enabled, or an Android Emulator (Android API 24+)
- **Internet Access**: Required on the device for Firebase Authentication, Cloud Firestore, Firebase Storage, and Razorpay checkout

## Firebase Configuration

Firebase is already configured and ready to use:
- Android config: `android/app/google-services.json`
- Dart options: `lib/firebase_options.dart`
- Android application ID: `com.faithhospital.faith_hospital_app` (`android/app/build.gradle.kts`)

## How to Run

Open PowerShell in `d:\New folder`:

### 1. Install Dependencies
```powershell
cd "d:\New folder"
C:\Users\sorx\develop\flutter\bin\flutter.bat pub get
```
*(If `flutter` is already in your `PATH`, you can use `flutter` instead of the full `.bat` path.)*

### 2. Check Connected Devices
```powershell
C:\Users\sorx\develop\flutter\bin\flutter.bat devices
```

### 3. Run the App on a Connected Device or Emulator
```powershell
C:\Users\sorx\develop\flutter\bin\flutter.bat run
```
Alternatively, open `d:\New folder` in **VS Code** or **Android Studio**, pick an Android device/emulator, and press **F5** / **Run** (`lib/main.dart`).

### 4. Install the Pre-built Debug APK Directly
A debug APK is located at `build/app/outputs/flutter-apk/app-debug.apk`:
```powershell
adb install "d:\New folder\build\app\outputs\flutter-apk\app-debug.apk"
```
Or copy `build/app/outputs/flutter-apk/app-debug.apk` to your Android device and open it to install.

## Build & Verification Commands

- **Static analysis**:
  ```powershell
  C:\Users\sorx\develop\flutter\bin\flutter.bat analyze
  ```
- **Unit & widget tests**:
  ```powershell
  C:\Users\sorx\develop\flutter\bin\flutter.bat test
  ```
- **Build Debug APK**:
  ```powershell
  C:\Users\sorx\develop\flutter\bin\flutter.bat build apk --debug
  ```
- **Build Release APK**:
  ```powershell
  C:\Users\sorx\develop\flutter\bin\flutter.bat build apk --release
  ```

## Cloud Function (Razorpay Capture Backend)

Payment capture runs through a Firebase Cloud Function (`functions/index.js`) so the Razorpay secret key is never shipped in the mobile app.

To deploy the function to `faith-hospital-nagaland` (requires Firebase Blaze plan):
```powershell
cd "d:\New folder\functions"
npm install
cd "d:\New folder"
firebase functions:secrets:set RAZORPAY_KEY_SECRET
firebase deploy --only functions
```
*(Run `node --test "d:\New folder\functions\test\capture.test.js"` to run the Cloud Function unit tests.)*

## Project Structure

- `lib/main.dart` — App entry point, Firebase initialization, and `MultiProvider` setup
- `lib/core/` — Theme colors (`app_colors.dart`, `app_theme.dart`) and static datasets/config (`app_data.dart`)
- `lib/models/` — Data models (`UserModel`, `DoctorModel`, `MedicineModel`, `CartItem`, `MriTestModel`, `AppointmentOrderModel`, `MedicineOrderModel`, `EventModel`, `NoticeModel`, `PrescriptionModel`, `HelpdeskModel`)
- `lib/services/` — `AuthProvider`, `CartProvider`, `FirebaseService`, `RazorpayService`, `StorageService`
- `lib/navigation/` — Root route constants (`app_router.dart`) and 5-tab nested navigator (`main_tabs_screen.dart`)
- `lib/screens/` — Auth, Home, Appointments, Orders, Events, and Account screens
- `lib/widgets/` — Shared header, toast, loader overlay, login prompt, cached image box, and calendar picker
- `assets/images/` & `assets/fonts/` — Bundled images, GIFs, and `Lato` / `Poppins` fonts
