import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spaceshare_project/screens/home/home_screen.dart';
// Adjust this import path to match your actual WelcomeScreen file location
import 'package:spaceshare_project/screens/auth/welcome_screen.dart';
import 'package:spaceshare_project/firebase_options.dart';

void main() async {
  // Ensures Flutter is fully initialized before starting Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with Options
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  // Create the repository instance
  final userRepository = FirebaseUserRepo();

  runApp(MyApp(userRepository: userRepository));
}

class MyApp extends StatelessWidget {
  final UserRepository userRepository;

  const MyApp({super.key, required this.userRepository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: userRepository,
      child: BlocProvider(
        create: (context) => AuthenticationBloc(userRepository: userRepository),
        child: MaterialApp(
          title: 'Space Share',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigoAccent),
            useMaterial3: true,
          ),
          // Switches between Home and Welcome screen automatically based on Auth State
          home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state.status == AuthenticationStatus.authenticated) {
                return const HomeScreen();
              } else {
                return const WelcomeScreen();
              }
            },
          ),
        ),
      ),
    );
  }
}
