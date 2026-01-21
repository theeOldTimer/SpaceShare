import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';

class MyAppView extends StatelessWidget {
  const MyAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SpaceShare',
      // This FORCES the marketplace to be the first thing the lecturers see.
      home: HomeScreen(), 
    );
  }
}