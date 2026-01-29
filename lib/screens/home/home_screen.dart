import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';
import 'profile_screen.dart';
import 'add_space_screen.dart';
import 'space_details_screen.dart';
import 'activity_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> favoriteSpaces = [];

  final List<Map<String, dynamic>> dummySpaces = const [
    {
      'name': 'Modern Executive Suite',
      'price': '25,000',
      'image':
          'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=800',
      'description':
          'A high-end executive suite perfect for corporate meetings.',
    },
    {
      'name': 'Co-working Hot Desk',
      'price': '1,200',
      'image':
          'https://images.unsplash.com/photo-1527192491265-7e15c55b1ed2?q=80&w=800',
      'description': 'Affordable and vibrant co-working space.',
    },
  ];

  Widget _buildAppBarButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onTap,
      ),
    );
  }

  void _toggleFavorite(Map<String, dynamic> space) {
    setState(() {
      final index = favoriteSpaces.indexWhere(
        (element) => element['name'] == space['name'],
      );
      if (index >= 0) {
        favoriteSpaces.removeAt(index);
      } else {
        favoriteSpaces.add(space);
      }
    });
  }

  void _shareSpace(BuildContext context, Map<String, dynamic> space) {
    final String content =
        "🏠 Check out this space on SpaceShare!\n\n"
        "📍 Name: ${space['name']}\n"
        "💰 Price: KSh ${space['price']}\n"
        "🔗 View: ${space['image']}\n\n"
        "Download SpaceShare to book now!";
    Share.share(content, subject: 'Check out this space!');
  }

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
    final bool isLiked = favoriteSpaces.any((e) => e['name'] == data['name']);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 220,
                width: double.infinity,
                child:
                    (data['image'] != null &&
                        data['image'].toString().startsWith('http'))
                    ? Image.network(data['image'], fit: BoxFit.cover)
                    : Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Column(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.9),
                      child: IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _toggleFavorite(data),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.9),
                      child: IconButton(
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.indigoAccent,
                        ),
                        onPressed: () => _shareSpace(context, data),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
                        data['name'] ?? 'Space',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "KSh ${data['price']}",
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
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SpaceDetailsScreen(spaceData: data),
                    ),
                  ),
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
            toolbarHeight: 75,
            backgroundColor: Colors.indigoAccent,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "SPACESHARE",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    letterSpacing: 1.5,
                    color: Colors.white.withOpacity(0.95),
                  ),
                ),
                Container(
                  height: 3,
                  width: 35,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: Colors.white54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
            actions: [
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('spaces')
                    .snapshots(),
                builder: (context, snapshot) {
                  return _buildAppBarButton(
                    icon: Icons.search,
                    onTap: () {
                      final docs = snapshot.data?.docs ?? [];
                      final all = [
                        ...docs.map((d) => d.data() as Map<String, dynamic>),
                        ...dummySpaces,
                      ];
                      showSearch(
                        context: context,
                        delegate: SpaceSearchDelegate(
                          allSpaces: all,
                          favoriteSpaces: favoriteSpaces,
                          onFavoriteToggle: _toggleFavorite,
                          onShare: (space) => _shareSpace(context, space),
                        ),
                      );
                    },
                  );
                },
              ),
              _buildAppBarButton(
                icon: Icons.dashboard_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ActivityScreen(),
                  ),
                ),
              ),
              _buildAppBarButton(
                icon: Icons.person_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
                      final docs = snapshot.data?.docs ?? [];
                      final list = [
                        ...docs.map((d) => d.data() as Map<String, dynamic>),
                        if (docs.isEmpty) ...dummySpaces,
                      ];
                      return ListView.builder(
                        itemCount: list.length,
                        padding: const EdgeInsets.only(top: 10, bottom: 150),
                        itemBuilder: (context, index) =>
                            _spaceTile(context, list[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FloatingActionButton.extended(
                heroTag: 'favBtn',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FavoritesScreen(favoriteSpaces: favoriteSpaces),
                    ),
                  );
                  setState(() {});
                },
                backgroundColor: Colors.redAccent,
                label: Text(
                  "Favorites (${favoriteSpaces.length})",
                  style: const TextStyle(color: Colors.white),
                ),
                icon: const Icon(Icons.favorite, color: Colors.white),
              ),
              const SizedBox(height: 12),
              FloatingActionButton.extended(
                heroTag: 'listBtn',
                onPressed: () => _showPicker(context),
                backgroundColor: Colors.indigoAccent,
                label: const Text(
                  "List a Space",
                  style: TextStyle(color: Colors.white),
                ),
                icon: const Icon(Icons.add_a_photo, color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FavoritesScreen extends StatefulWidget {
  final List<Map<String, dynamic>> favoriteSpaces;
  const FavoritesScreen({super.key, required this.favoriteSpaces});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Favorites"),
        backgroundColor: Colors.redAccent,
      ),
      body: widget.favoriteSpaces.isEmpty
          ? const Center(child: Text("No favorites yet!"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.favoriteSpaces.length,
              itemBuilder: (context, index) {
                final item = widget.favoriteSpaces[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item['image'] ?? '',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image),
                      ),
                    ),
                    title: Text(
                      item['name'] ?? 'Space',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("KSh ${item['price'] ?? '0'}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.indigoAccent,
                          ),
                          onPressed: () => Share.share(
                            "🏠 ${item['name']} - KSh ${item['price']}\nSpaceShare",
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => setState(
                            () => widget.favoriteSpaces.removeAt(index),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class SpaceSearchDelegate extends SearchDelegate {
  final List<Map<String, dynamic>> allSpaces;
  final List<Map<String, dynamic>> favoriteSpaces;
  final Function(Map<String, dynamic>) onFavoriteToggle;
  final Function(Map<String, dynamic>) onShare;

  SpaceSearchDelegate({
    required this.allSpaces,
    required this.favoriteSpaces,
    required this.onFavoriteToggle,
    required this.onShare,
  });

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => _searchLogic(context);

  @override
  Widget buildSuggestions(BuildContext context) => _searchLogic(context);

  Widget _searchLogic(BuildContext context) {
    final results = allSpaces
        .where(
          (s) => (s['name'] ?? '').toString().toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    if (results.isEmpty) return const Center(child: Text("No spaces found."));

    return ListView.builder(
      itemCount: results.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final data = results[index];
        final bool isLiked = favoriteSpaces.any(
          (e) => e['name'] == data['name'],
        );

        // Return same tile style as main screen for consistency
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: (data['image'] != null)
                        ? Image.network(data['image'], fit: BoxFit.cover)
                        : Container(color: Colors.grey[200]),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          onFavoriteToggle(data);
                          (context as Element).markNeedsBuild();
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['name'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "KSh ${data['price']}",
                          style: const TextStyle(
                            color: Colors.indigoAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigoAccent,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SpaceDetailsScreen(spaceData: data),
                        ),
                      ),
                      child: const Text(
                        "Book",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
