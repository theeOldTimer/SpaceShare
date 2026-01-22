import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart'; // Ensure this matches your package name
import 'app.dart';
import 'firebase_options.dart';
import 'simple_bloc_observer.dart';

void main() async {
  // 1. Ensure Flutter bindings are ready before any async work
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // 2. Initialize Firebase using the platform-specific options we fixed
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 3. Activate the Observer to track Login/Logout events in the console
    Bloc.observer = SimpleBlocObserver();

    // 4. Initialize the Repository instance
    final userRepository = FirebaseUserRepo();

    // 5. Run the app, passing the repository into the MyApp widget
    runApp(MyApp(userRepository: userRepository));
    
  } catch (e) {
    // Catch initialization errors (helps debug Emulator connection issues)
    debugPrint("Firebase Initialization Error: $e");
  }
}