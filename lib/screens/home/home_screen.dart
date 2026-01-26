import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:user_repository/user_repository.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';
import 'profile_screen.dart';
import 'add_space_screen.dart';
import 'space_details_screen.dart'; // Ensure you create this file next

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> dummySpaces = const [
    {
      'name': 'Modern Executive Suite',
      'price': '25,000',
      'image':
          'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=800',
      'description':
          'A high-end executive suite perfect for corporate meetings and focused work sessions.',
    },
    {
      'name': 'Co-working Hot Desk',
      'price': '1,200',
      'image':
          'https://images.unsplash.com/photo-1527192491265-7e15c55b1ed2?q=80&w=800',
      'description':
          'Affordable and vibrant co-working space with high-speed internet and coffee.',
    },
    {
      'name': 'Creative Photo Studio',
      'price': '15,000',
      'image':
          'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=800',
      'description':
          'Professional studio with natural lighting and equipment for your next creative project.',
    },
  ];

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? selectedImage = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (selectedImage != null && context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddSpaceScreen(imagePath: selectedImage.path),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Error accessing media.")));
      }
    }
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bc) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Colors.indigoAccent,
              ),
              title: const Text('Upload from Storage'),
              onTap: () {
                Navigator.pop(bc);
                _pickImage(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_camera,
                color: Colors.indigoAccent,
              ),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(bc);
                _pickImage(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _spaceTile(BuildContext context, Map<String, dynamic> data) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 220,
            width: double.infinity,
            child:
                (data['image'] != null &&
                    data['image'].toString().startsWith('http'))
                ? Image.network(
                    data['image'],
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.broken_image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Container(
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.image,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'] ?? 'Studio Apartment',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "KSh ${data['price'] ?? '15,000'}",
                        style: const TextStyle(
                          color: Colors.indigoAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigoAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    // NAVIGATE TO DETAILS INSTEAD OF SHOWING SNACKBAR
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SpaceDetailsScreen(spaceData: data),
                      ),
                    );
                  },
                  child: const Text(
                    "Book Now",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        final user = state.user;
        final String firstName = (user?.name != null && user!.name.isNotEmpty)
            ? user.name.trim().split(' ')[0]
            : "Explorer";

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            elevation: 0,
            title: const Text(
              "SPACESHARE",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.indigoAccent,
            actions: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white24,
                    backgroundImage:
                        (user?.picture != null && user!.picture!.isNotEmpty)
                        ? NetworkImage(user.picture!)
                        : null,
                    child: (user?.picture == null || user!.picture!.isEmpty)
                        ? Text(
                            firstName[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  "Hello, $firstName 👋",
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.indigoAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  "Find your next space",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('spaces')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data?.docs ?? [];
                      final displayList = docs.isEmpty
                          ? dummySpaces
                          : docs
                                .map(
                                  (doc) => doc.data() as Map<String, dynamic>,
                                )
                                .toList();

                      return ListView.builder(
                        itemCount: displayList.length,
                        padding: const EdgeInsets.only(top: 10),
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return _spaceTile(context, displayList[index]);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showPicker(context),
            backgroundColor: Colors.indigoAccent,
            label: const Text(
              "List a Space",
              style: TextStyle(color: Colors.white),
            ),
            icon: const Icon(Icons.add_a_photo, color: Colors.white),
          ),
        );
      },
    );
  }
}
