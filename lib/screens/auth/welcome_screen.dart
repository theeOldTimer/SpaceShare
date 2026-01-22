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
    // length 2 for Sign In and Sign Up
    tabController = TabController(initialIndex: 0, length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=2000',
              fit: BoxFit.cover,
            ),
          ),
          
          // 2. DARK OVERLAY
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
            ),
          ),

          // 3. ACTUAL CONTENT
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),
                const Text(
                  "SPACESHARE",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 30),
                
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
                
                // Content Area - Wrapped in Expanded to fill remaining space
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    children: const [
                      // Wrapping in SingleChildScrollView here prevents keyboard overlap errors
                      SingleChildScrollView(child: SignInScreen()),
                      SingleChildScrollView(child: SignUpScreen()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}