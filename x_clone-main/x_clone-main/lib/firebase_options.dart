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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCDk1ER62gv7JHHuh81u0e2ni4A3TkonEE',
    authDomain: 'x-clone-7bbd1.firebaseapp.com',
    projectId: 'x-clone-7bbd1',
    storageBucket: 'x-clone-7bbd1.firebasestorage.app',
    messagingSenderId: '871836880287',
    appId: '1:871836880287:web:dfb8c1316acec9d56881aa',
    measurementId: 'G-NQCNV5ZVXD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCDk1ER62gv7JHHuh81u0e2ni4A3TkonEE',
    appId: '1:871836880287:android:dfb8c1316acec9d56881aa',
    messagingSenderId: '871836880287',
    projectId: 'x-clone-7bbd1',
    storageBucket: 'x-clone-7bbd1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCDk1ER62gv7JHHuh81u0e2ni4A3TkonEE',
    appId: '1:871836880287:ios:dfb8c1316acec9d56881aa',
    messagingSenderId: '871836880287',
    projectId: 'x-clone-7bbd1',
    storageBucket: 'x-clone-7bbd1.firebasestorage.app',
    iosBundleId: 'com.example.xCloneNew',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCDk1ER62gv7JHHuh81u0e2ni4A3TkonEE',
    appId: '1:871836880287:ios:dfb8c1316acec9d56881aa',
    messagingSenderId: '871836880287',
    projectId: 'x-clone-7bbd1',
    storageBucket: 'x-clone-7bbd1.firebasestorage.app',
    iosBundleId: 'com.example.xCloneNew',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCDk1ER62gv7JHHuh81u0e2ni4A3TkonEE',
    appId: '1:871836880287:web:dfb8c1316acec9d56881aa',
    messagingSenderId: '871836880287',
    projectId: 'x-clone-7bbd1',
    storageBucket: 'x-clone-7bbd1.firebasestorage.app',
    measurementId: 'G-NQCNV5ZVXD',
  );
}
