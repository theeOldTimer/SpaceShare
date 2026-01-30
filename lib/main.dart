import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:user_repository/user_repository.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spaceshare_project/screens/home/home_screen.dart';
import 'package:spaceshare_project/screens/auth/welcome_screen.dart';

void main() async {
  // 1. MUST BE FIRST
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Load Environment Variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("CRITICAL: .env file missing or failed to load! $e");
  }

  // 3. Initialize Supabase correctly using variable names
  // If dotenv fails, we fall back to the strings directly so the app still works
  final String url =
      dotenv.env['SUPABASE_URL'] ?? 'https://ytqnpjjhzawzateuubzl.supabase.co';
  final String anonKey =
      dotenv.env['SUPABASE_ANON_KEY'] ??
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl0cW5wampoemF3emF0ZXV1YnpsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk3MDA1NjMsImV4cCI6MjA4NTI3NjU2M30.aePq-o5m8UnLgkZLL_dGdhoyldBtwPv-DBxHcH0pmEY';

  await Supabase.initialize(url: url, anonKey: anonKey);

  // 4. Initialize Repositories
  final userRepository = SupabaseUserRepo();
  final propertyRepo = SupabasePropertyRepo();
  final bookingRepo = SupabaseBookingRepo();

  runApp(
    MyApp(
      userRepository: userRepository,
      propertyRepository: propertyRepo,
      bookingRepository: bookingRepo,
    ),
  );
}

class MyApp extends StatelessWidget {
  final UserRepository userRepository;
  final SupabasePropertyRepo propertyRepository;
  final SupabaseBookingRepo bookingRepository;

  const MyApp({
    super.key,
    required this.userRepository,
    required this.propertyRepository,
    required this.bookingRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: userRepository),
        RepositoryProvider.value(value: propertyRepository),
        RepositoryProvider.value(value: bookingRepository),
      ],
      child: BlocProvider(
        // The Bloc starts listening to Supabase Auth changes immediately here
        create: (context) => AuthenticationBloc(userRepository: userRepository),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SpaceShare',
          theme: ThemeData.dark().copyWith(
            primaryColor: Colors.indigoAccent,
            scaffoldBackgroundColor: Colors.black,
            colorScheme: const ColorScheme.dark(
              primary: Colors.indigoAccent,
              secondary: Colors.indigoAccent,
            ),
          ),
          home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state.status == AuthenticationStatus.authenticated) {
                return const HomeScreen();
              } else if (state.status == AuthenticationStatus.unauthenticated) {
                return const WelcomeScreen();
              } else {
                // This is the "Unknown" or "Loading" state during initial boot
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(
                      color: Colors.indigoAccent,
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
