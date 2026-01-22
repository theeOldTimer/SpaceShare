import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'app_view.dart';
import 'blocs/authentication_bloc/authentication_bloc.dart';

class MyApp extends StatelessWidget {
  final UserRepository userRepository;
  
  // Use named parameter for clarity
  const MyApp({
    required this.userRepository, 
    super.key
  });

  @override
  Widget build(BuildContext context) {
    // 1. RepositoryProvider makes the UserRepository accessible to any child Bloc
    return RepositoryProvider.value(
      value: userRepository,
      child: BlocProvider(
        // 2. AuthenticationBloc is initialized here and stays alive for the whole app
        create: (context) => AuthenticationBloc(
          userRepository: userRepository
        ),
        child: const MyAppView(),
      ),
    );
  }
}