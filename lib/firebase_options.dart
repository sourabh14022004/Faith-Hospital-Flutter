import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBmH1aXa4ZfiSh3vu_X6ep3rGgtuFsHQbE',
    appId: '1:52055499074:android:5ae239388b4aa96c0a28db',
    messagingSenderId: '52055499074',
    projectId: 'faith-hospital-nagaland',
    storageBucket: 'faith-hospital-nagaland.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAN2TAg4XzNPsEsOfpNmOrMpfvHPDdLS0w',
    appId: '1:52055499074:web:dd0f1a69a94038d70a28db',
    messagingSenderId: '52055499074',
    projectId: 'faith-hospital-nagaland',
    authDomain: 'faith-hospital-nagaland.firebaseapp.com',
    storageBucket: 'faith-hospital-nagaland.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBmH1aXa4ZfiSh3vu_X6ep3rGgtuFsHQbE',
    appId: '1:52055499074:android:5ae239388b4aa96c0a28db',
    messagingSenderId: '52055499074',
    projectId: 'faith-hospital-nagaland',
    storageBucket: 'faith-hospital-nagaland.firebasestorage.app',
    iosBundleId: 'com.faithhospital.faith_hospital_app',
  );
}
