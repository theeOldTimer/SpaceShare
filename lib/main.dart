import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:user_repository/user_repository.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spaceshare_project/screens/home/home_screen.dart';
import 'package:spaceshare_project/screens/auth/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("CRITICAL: .env file missing or failed to load! $e");
  }

  final String url =
      dotenv.env['SUPABASE_URL'] ?? 'https://ytqnpjjhzawzateuubzl.supabase.co';
  final String anonKey =
      dotenv.env['SUPABASE_ANON_KEY'] ??
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl0cW5wampoemF3emF0ZXV1YnpsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk3MDA1NjMsImV4cCI6MjA4NTI3NjU2M30.aePq-o5m8UnLgkZLL_dGdhoyldBtwPv-DBxHcH0pmEY';

  await Supabase.initialize(url: url, anonKey: anonKey);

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
    // Brand Colors
    const Color primaryIndigo = Color(0xFF1A1A1A); // Dark Charcoal
    const Color accentGold = Color(0xFFC5A358); // Gold

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: userRepository),
        RepositoryProvider.value(value: propertyRepository),
        RepositoryProvider.value(value: bookingRepository),
      ],
      child: BlocProvider(
        create: (context) => AuthenticationBloc(userRepository: userRepository),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SpaceShare',
          theme: ThemeData.dark().copyWith(
            primaryColor: primaryIndigo,
            scaffoldBackgroundColor: Colors.black,
            colorScheme: const ColorScheme.dark(
              primary: primaryIndigo,
              secondary: accentGold,
              surface: Color(0xFF1E1E1E),
            ),

            // 1. GLOBAL TEXT FIX (For inputs and general readability)
            textTheme: const TextTheme(
              bodyLarge: TextStyle(
                color: Colors.white,
              ), // Default text white for dark mode
              bodyMedium: TextStyle(color: Colors.white70),
            ),

            // 2. GLOBAL BUTTON THEME
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryIndigo, // Button background
                foregroundColor: Colors.white, // Button text color
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            // 3. GLOBAL INPUT THEME (The fix for your invisible typing)
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey[900], // Dark background for dark mode
              labelStyle: const TextStyle(color: Colors.white70),
              hintStyle: const TextStyle(color: Colors.white30),
              // This is crucial: ensures text color inside is visible
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white10),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: accentGold, width: 2),
              ),
            ),
          ),
          home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state.status == AuthenticationStatus.authenticated) {
                return const HomeScreen();
              } else if (state.status == AuthenticationStatus.unauthenticated) {
                return const WelcomeScreen();
              } else {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(color: accentGold),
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
