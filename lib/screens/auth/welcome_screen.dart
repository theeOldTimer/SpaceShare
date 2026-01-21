import 'package:flutter/material.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(initialIndex: 0, length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack( // Using Stack to put the image behind the content
        children: [
          // 1. BACKGROUND IMAGE
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=2000'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // 2. DARK OVERLAY (To make your tabs and text readable)
          Container(
            color: Colors.black.withOpacity(0.4),
          ),

          // 3. ACTUAL CONTENT
          SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  // Updated Brand Name
                  const Text(
                    "SPACESHARE",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // White looks better on dark background
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 50),
                  
                  // The Tab Bar
                  TabBar(
                    controller: tabController,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white70,
                    indicatorColor: Colors.indigoAccent,
                    indicatorWeight: 3,
                    tabs: const [
                      Tab(text: "Sign In"),
                      Tab(text: "Sign Up"),
                    ],
                  ),
                  
                  // Content Area
                  Expanded(
                    child: Container(
                      // Optional: adds a slight frost effect to the form area
                      color: Colors.black12, 
                      child: TabBarView(
                        controller: tabController,
                        children: const [
                          SignInScreen(),
                          SignUpScreen(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}