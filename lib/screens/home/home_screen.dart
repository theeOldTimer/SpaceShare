import 'package:flutter/material.dart';
import '../auth/welcome_screen.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // NEW NAME: SpaceShare
        title: const Text("SPACESHARE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.indigoAccent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
              );
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Find your next space",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Book unique rooms, villas, and creative spaces.",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 20),
            
            const Text(
              "Available Properties:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            
            // The list now uses high-quality images instead of icons
            Expanded(
              child: ListView(
                children: [
                  _spaceTile("Luxury Beachfront Villa", "KSh 25,000 / night", "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?q=80&w=500"),
                  _spaceTile("Modern Studio Apartment", "KSh 4,500 / night", "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?q=80&w=500"),
                  _spaceTile("Private Office Suite", "KSh 2,000 / day", "https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=500"),
                  _spaceTile("Rustic Countryside Cottage", "KSh 8,000 / night", "https://images.unsplash.com/photo-1500382017468-9049fed747ef?q=80&w=500"),
                  _spaceTile("Creative Photo Studio", "KSh 1,500 / hr", "https://images.unsplash.com/photo-1598425237654-4fc758e50a93?q=80&w=500"),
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
  }

  // Updated Helper method to show PROPERTY IMAGES
  Widget _spaceTile(String title, String rate, String imageUrl) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias, // Important to round the image corners
      child: Column(
        children: [
          // THE IMAGE CONTAINER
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
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(rate, style: const TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold)),
            trailing: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigoAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Book"),
            ),
          ),
        ],
      ),
    );
  }
}