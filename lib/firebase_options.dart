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
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD9m5JqTfzU4pr2nbGv_ufALs-AiwJPPXA',
    appId: '1:17050559753:web:5dcc6327efeea1bb2e5fd8',
    messagingSenderId: '17050559753',
    projectId: 'eventlyapp-c2790',
    authDomain: 'eventlyapp-c2790.firebaseapp.com',
    storageBucket: 'eventlyapp-c2790.firebasestorage.app',
    measurementId: 'G-6Q93H1K893',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDAwVUVVyNcllDUg1sJqCEtV30hxA_poQs',
    appId: '1:17050559753:android:fa74e8ce414ef7392e5fd8',
    messagingSenderId: '17050559753',
    projectId: 'eventlyapp-c2790',
    storageBucket: 'eventlyapp-c2790.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDGy5TTd-1el0NqN7rtxSELFzYmB09USv8',
    appId: '1:17050559753:ios:48ebe191a2ae90a32e5fd8',
    messagingSenderId: '17050559753',
    projectId: 'eventlyapp-c2790',
    storageBucket: 'eventlyapp-c2790.firebasestorage.app',
    iosClientId:
        '17050559753-0ji4u82ggjfnn6r9jht9e10pb3s42nq1.apps.googleusercontent.com',
    iosBundleId: 'com.example.events',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDGy5TTd-1el0NqN7rtxSELFzYmB09USv8',
    appId: '1:17050559753:ios:48ebe191a2ae90a32e5fd8',
    messagingSenderId: '17050559753',
    projectId: 'eventlyapp-c2790',
    storageBucket: 'eventlyapp-c2790.firebasestorage.app',
    iosClientId:
        '17050559753-0ji4u82ggjfnn6r9jht9e10pb3s42nq1.apps.googleusercontent.com',
    iosBundleId: 'com.example.events',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD9m5JqTfzU4pr2nbGv_ufALs-AiwJPPXA',
    appId: '1:17050559753:web:bec36e1f4e3e5da02e5fd8',
    messagingSenderId: '17050559753',
    projectId: 'eventlyapp-c2790',
    authDomain: 'eventlyapp-c2790.firebaseapp.com',
    storageBucket: 'eventlyapp-c2790.firebasestorage.app',
    measurementId: 'G-R5FVNBKSVK',
  );
}
