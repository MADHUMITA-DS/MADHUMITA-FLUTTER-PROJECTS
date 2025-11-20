// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCv4PvAQbbXH79pA9C-cLxSx3hK4wCUqpw',
    appId: '1:427696727529:web:f791b16f80c4ddd3d05778',
    messagingSenderId: '427696727529',
    projectId: 'auction-app-f0a4f',
    authDomain: 'auction-app-f0a4f.firebaseapp.com',
    storageBucket: 'auction-app-f0a4f.firebasestorage.app',
    measurementId: 'G-PWMJG8P3VF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCv4PvAQbbXH79pA9C-cLxSx3hK4wCUqpw',
    appId: '1:427696727529:android:f791b16f80c4ddd3d05778',
    messagingSenderId: '427696727529',
    projectId: 'auction-app-f0a4f',
    storageBucket: 'auction-app-f0a4f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCv4PvAQbbXH79pA9C-cLxSx3hK4wCUqpw',
    appId: '1:427696727529:ios:f791b16f80c4ddd3d05778',
    messagingSenderId: '427696727529',
    projectId: 'auction-app-f0a4f',
    storageBucket: 'auction-app-f0a4f.firebasestorage.app',
    iosBundleId: 'com.example.auctionApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCv4PvAQbbXH79pA9C-cLxSx3hK4wCUqpw',
    appId: '1:427696727529:web:f791b16f80c4ddd3d05778',
    messagingSenderId: '427696727529',
    projectId: 'auction-app-f0a4f',
    authDomain: 'auction-app-f0a4f.firebaseapp.com',
    storageBucket: 'auction-app-f0a4f.firebasestorage.app',
    measurementId: 'G-PWMJG8P3VF',
  );
}
