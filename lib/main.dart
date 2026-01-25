import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spaceshare_project/screens/home/home_screen.dart';
import 'package:spaceshare_project/utils/db_seeder.dart';
// 1. IMPORT your generated firebase options
import 'package:spaceshare_project/firebase_options.dart'; 

void main() async {
  // Ensures Flutter is fully initialized before starting Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Initialize Firebase with Options (Crucial for Chrome/Web)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  
  // 3. SEED DATA: Fill your Firestore with the initial items.
  // NOTE: Once items appear on your phone/screen, comment this out 
  // to prevent duplicate items every time the app restarts.
  // await seedSpaces(); 

  // Match the class name in your firebase_user_repo.dart
  final userRepository = FirebaseUserRepo();

  runApp(MyApp(userRepository: userRepository));
}

class MyApp extends StatelessWidget {
  final UserRepository userRepository;

  const MyApp({super.key, required this.userRepository});

  @override
  Widget build(BuildContext context) {
    // Provide the repository and bloc to the entire app
    return RepositoryProvider.value(
      value: userRepository,
      child: BlocProvider(
        create: (context) => AuthenticationBloc(
          userRepository: userRepository,
        ),
        child: MaterialApp(
          title: 'Space Share',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigoAccent),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}