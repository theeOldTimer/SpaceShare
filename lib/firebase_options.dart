import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
  apiKey: "AIzaSyBw6n06vnhH62KlgKLYKTz-T1LdJtT3aWc",
  authDomain: "munch-app-7cb68.firebaseapp.com",
  projectId: "munch-app-7cb68",
  storageBucket: "munch-app-7cb68.firebasestorage.app",
  messagingSenderId: "606855003021",
  appId: "1:606855003021:web:7afb7dd7021b61e0155bc4"
  );
}