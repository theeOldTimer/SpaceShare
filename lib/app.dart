// the main file will redirect to the app file 
//where we will call all of 
//our repository like the authentication bloc 
//that will be running through out the app
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'app_view.dart';
import 'blocs/authentication_bloc/authentication_bloc.dart';

class MyApp extends StatelessWidget {
  final UserRepository userRepository;
  const MyApp(this.userRepository, {super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: userRepository,
      child: BlocProvider(
        create: (context) => AuthenticationBloc(
          userRepository: userRepository
        ),
        child: const MyAppView(),
      ),
    );
  }
}