import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart'; // Ensure this is imported
import '../../blocs/authentication_bloc/authentication_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.indigoAccent,
        elevation: 0,
      ),
      body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, state) {
          if (state.user == null) {
            return const Center(child: Text("No user data found."));
          }

          return SingleChildScrollView( // Added scroll view to allow for booking list
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.indigoAccent,
                        child: Text(
                          state.user!.name.isNotEmpty ? state.user!.name[0].toUpperCase() : "?",
                          style: const TextStyle(fontSize: 40, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
                
                _profileItem(Icons.person, "Full Name", state.user!.name),
                _profileItem(Icons.email, "Email Address", state.user!.email),
                _profileItem(Icons.fingerprint, "User ID", state.user!.userId),

                const SizedBox(height: 20),
                const Text(
                  "My Bookings",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Divider(),

                // FETCHING LOGS FROM FIRESTORE
                FutureBuilder<List<Booking>>(
                  future: context.read<UserRepository>().getBookings(state.user!.userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text("No bookings logged yet.")),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true, // Crucial for ListView inside Column
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final booking = snapshot.data![index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.home_work, color: Colors.indigoAccent),
                            title: Text(booking.spaceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("Booked on: ${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}"),
                            trailing: Text(
                              booking.price.split('/')[0], // Shows price without the "/ night"
                              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 40),
                
                // Sign Out Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<AuthenticationBloc>().add(SignOutRequired());
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text("Sign Out", style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _profileItem(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigoAccent),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text(value, 
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}