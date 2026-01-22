import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart'; // Ensure this is imported
import '../../blocs/authentication_bloc/authentication_bloc.dart';
import 'profile_screen.dart'; 
import 'package:user_repository/user_repository.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        final String displayName = (state.user?.name != null && state.user!.name.isNotEmpty) 
            ? state.user!.name 
            : "Guest";

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text(
              "SPACESHARE",
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            backgroundColor: Colors.indigoAccent,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                icon: const Icon(Icons.account_circle_outlined),
                tooltip: "Profile",
              ),
              IconButton(
                onPressed: () {
                  context.read<AuthenticationBloc>().add(const SignOutRequired());
                },
                icon: const Icon(Icons.logout),
                tooltip: "Logout",
              )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, $displayName!",
                  style: const TextStyle(
                    fontSize: 18, 
                    color: Colors.indigoAccent, 
                    fontWeight: FontWeight.w600
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Find your next space",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const Text(
                  "Book unique rooms, villas, and creative spaces.",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      // Pass context to the helper method
                      _spaceTile(context, "Luxury Beachfront Villa", "KSh 25,000 / night", "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?q=80&w=500"),
                      _spaceTile(context, "Modern Studio Apartment", "KSh 4,500 / night", "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?q=80&w=500"),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {},
            backgroundColor: Colors.indigoAccent,
            icon: const Icon(Icons.add_business),
            label: const Text("List a Space"),
          ),
        );
      },
    );
  }

  // 1. ADDED BuildContext context to parameters
  Widget _spaceTile(BuildContext context, String title, String rate, String imageUrl) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Image.network(
            imageUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 180,
              color: Colors.grey[200],
              child: const Icon(Icons.image_not_supported),
            ),
          ),
          ListTile(
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(rate,
                style: const TextStyle(
                    color: Colors.indigoAccent, fontWeight: FontWeight.bold)),
            trailing: ElevatedButton(
              onPressed: () async {
                // 2. Logic to create a Booking Log
                final userState = context.read<AuthenticationBloc>().state;
                
                if (userState.user != null && userState.user!.userId.isNotEmpty) {
                  final newBooking = Booking(
                    bookingId: DateTime.now().millisecondsSinceEpoch.toString(),
                    userId: userState.user!.userId,
                    userName: userState.user!.name,
                    spaceName: title,
                    price: rate,
                    bookingDate: DateTime.now(),
                  );

                  try {
                    // Call the repo to save to Firestore
                    await context.read<UserRepository>().createBooking(newBooking);
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.green,
                        content: Text("Booking Successful for $title!"),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Booking failed. Try again.")),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                  foregroundColor: Colors.white),
              child: const Text("Book"),
            ),
          ),
        ],
      ),
    );
  }
}