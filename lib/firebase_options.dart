import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyBw6n06vnhH62KlgKLYKTz-T1LdJtT3aWc',
    appId: '1:606855003021:web:7afb7dd7021b61e0155bc4',
    messagingSenderId: '606855003021',
    projectId: 'munch-app-7cb68',
    authDomain: 'munch-app-7cb68.firebaseapp.com',
    storageBucket: 'munch-app-7cb68.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    // REPLACED: Use the key found in google-services.json
    apiKey: 'AIzaSyBw6n06vnhH62KlgKLYKTz-T1LdJtT3aWc',
    appId: '1:606855003021:android:7afb7dd7021b61e0155bc4',
    messagingSenderId: '606855003021',
    projectId: 'munch-app-7cb68',
    storageBucket: 'munch-app-7cb68.firebasestorage.app',
  );
}
