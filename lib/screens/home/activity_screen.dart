import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:user_repository/user_repository.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  Future<void> _deleteListing(BuildContext context, String docId, String imageUrl) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Listing?"),
        content: const Text("This will permanently remove your space."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection('spaces').doc(docId).delete();
      if (imageUrl.contains('firebase')) {
        await FirebaseStorage.instance.refFromURL(imageUrl).delete();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("My Activity", style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.indigoAccent,
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.history), text: "Bookings"),
              Tab(icon: Icon(Icons.business_center), text: "My Listings"),
            ],
          ),
        ),
        body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
          builder: (context, state) {
            final userId = state.user?.userId ?? '';
            return TabBarView(
              children: [
                _buildBookingsTab(context, userId),
                _buildListingsTab(context, userId),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBookingsTab(BuildContext context, String userId) {
    return FutureBuilder<List<Booking>>(
      future: context.read<UserRepository>().getBookings(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No bookings yet."));
        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final booking = snapshot.data![index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.event, color: Colors.indigoAccent),
                title: Text(booking.spaceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Date: ${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}"),
                trailing: Text(booking.price, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildListingsTab(BuildContext context, String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('spaces').where('userId', isEqualTo: userId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("You haven't listed any spaces."));
        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: data['image'] != null ? Image.network(data['image'], width: 50, fit: BoxFit.cover) : const Icon(Icons.image),
                title: Text(data['name'] ?? 'Unnamed Space'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteListing(context, docs[index].id, data['image'] ?? ''),
                ),
              ),
            );
          },
        );
      },
    );
  }
}