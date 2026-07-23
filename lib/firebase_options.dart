import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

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
            'DefaultFirebaseOptions have not been configured for linux.');
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB3-DKGKDYcWyQieuFhNmsLFJOhHwZl0T4',
    appId: '1:436504726403:web:910018da2b1b7b8e5f84b6',
    messagingSenderId: '436504726403',
    projectId: 'hospital-mng-4b633',
    authDomain: 'hospital-mng-4b633.firebaseapp.com',
    databaseURL: 'https://hospital-mng-4b633-default-rtdb.firebaseio.com',
    storageBucket: 'hospital-mng-4b633.firebasestorage.app',
    measurementId: 'G-Y44NE983QK',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAm_bcaeJrx8gGEdqx8zHrOS9gXMH-dNC0',
    appId: '1:436504726403:android:358efd1dd97382945f84b6',
    messagingSenderId: '436504726403',
    projectId: 'hospital-mng-4b633',
    storageBucket: 'hospital-mng-4b633.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDUMMY_IOS_API_KEY',
    appId: '1:000000000000:ios:000000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-hospital-management-system',
    storageBucket: 'smart-hospital-management-system.firebasestorage.app',
    iosBundleId: 'com.example.hospitalmngSystem',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDUMMY_MACOS_API_KEY',
    appId: '1:000000000000:macos:000000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-hospital-management-system',
    storageBucket: 'smart-hospital-management-system.firebasestorage.app',
    iosBundleId: 'com.example.hospitalmngSystem',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDUMMY_WINDOWS_API_KEY',
    appId: '1:000000000000:windows:000000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-hospital-management-system',
    storageBucket: 'smart-hospital-management-system.firebasestorage.app',
  );
}
