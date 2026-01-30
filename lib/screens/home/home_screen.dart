import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart'; // Added for sharing functionality

// Internal Project Imports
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
  final SupabaseClient supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  // Theme Constants - Indigo Professional Palette
  final Color _accentColor = const Color(0xFF5C6BC0); // Consistent Indigo
  final Color _bgLight = Colors.white;
  final Color _cardColor = const Color(0xFFF8F9FA);
  final Color _textMain = const Color(0xFF1A1A1A);

  late Stream<List<Map<String, dynamic>>> _spacesStream;
  List<Map<String, dynamic>> _currentSpacesList = [];
  String _selectedCategory = "All";

  @override
  void initState() {
    super.initState();
    _initStream();
  }

  void _initStream() {
    var query = supabase.from('spaces').stream(primaryKey: ['id']);
    if (_selectedCategory != "All") {
      _spacesStream = query
          .eq('category', _selectedCategory)
          .order('created_at', ascending: false);
    } else {
      _spacesStream = query.order('created_at', ascending: false);
    }
  }

  Future<void> _handleRefresh() async {
    setState(() => _initStream());
  }

  // Sharing Logic
  void _shareSpace(Map<String, dynamic> data) {
    final String title = data['title'] ?? 'Premium Space';
    final String price = data['price']?.toString() ?? "0";
    final String url = data['image_url'] ?? '';

    Share.share(
      'Check out this amazing space: $title\n'
      'Price: KSh $price / day\n'
      'Find more on SpaceShare!',
      subject: 'Look at this space!',
    );
  }

  void _showClaimBottomSheet(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Secure Booking",
              style: TextStyle(
                color: _accentColor,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data['title'] ?? "Premium Space",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textMain,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showStatusSnack("Initiating payment gateway...");
                },
                child: const Text(
                  "CONFIRM & PAY",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Maybe later",
                style: TextStyle(
                  color: Colors.black45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleListASpace() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      _showStatusSnack("Location access required to list.", isError: true);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MapPickerScreen(
            initialLocation: LatLng(position.latitude, position.longitude),
            onLocationSelected: (loc) => _showImagePicker(context, loc),
          ),
        ),
      );
    } catch (e) {
      debugPrint("Location Error: $e");
    }
  }

  void _toggleFavorite(Map<String, dynamic> space) {
    setState(() {
      final id = space['id']?.toString() ?? space['name'];
      final idx = favoriteSpaces.indexWhere(
        (e) => (e['id']?.toString() ?? e['name']) == id,
      );
      idx >= 0 ? favoriteSpaces.removeAt(idx) : favoriteSpaces.add(space);
    });
  }

  void _showStatusSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.redAccent : _accentColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        final String name = state.user?.name?.split(' ').first ?? "Explorer";
        return Scaffold(
          backgroundColor: _bgLight,
          appBar: _buildAppBar(context),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(name),
              _buildCategoryTabs(),
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _spacesStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: _accentColor),
                      );
                    }
                    _currentSpacesList = snapshot.data ?? [];
                    if (_currentSpacesList.isEmpty) return _buildEmptyState();

                    return RefreshIndicator(
                      color: _accentColor,
                      onRefresh: _handleRefresh,
                      child: ListView.builder(
                        itemCount: _currentSpacesList.length,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                        itemBuilder: (context, i) =>
                            _spaceCard(context, _currentSpacesList[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: _buildFab(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      title: Text(
        "SPACESHARE",
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: _accentColor,
          letterSpacing: 2,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.search_rounded, color: _textMain),
          onPressed: () => showSearch(
            context: context,
            delegate: SpaceSearchDelegate(
              allSpaces: _currentSpacesList,
              favoriteSpaces: favoriteSpaces,
              onFavoriteToggle: _toggleFavorite,
              onClaim: (data) => _showClaimBottomSheet(context, data),
              buildCard: _spaceCard,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.grid_view_rounded, color: _textMain),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ActivityScreen()),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "HELLO, $name",
            style: TextStyle(
              fontSize: 12,
              color: _accentColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Find your vibe.",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: _textMain,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final categories = ["All", "Villas", "Studios", "Apartments", "Offices"];
    return Container(
      height: 45,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                if (isSelected) return;
                setState(() {
                  _selectedCategory = categories[index];
                  _initStream();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? _accentColor : _cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? Colors.white : Colors.black54,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _spaceCard(BuildContext context, Map<String, dynamic> data) {
    final bool isLiked = favoriteSpaces.any(
      (e) =>
          (e['id']?.toString() ?? e['name']) ==
          (data['id']?.toString() ?? data['name']),
    );
    final String price = data['price']?.toString() ?? "0";

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SpaceDetailsScreen(spaceData: data)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Image.network(
                    data['image_url'] ?? 'https://via.placeholder.com/400',
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                // Top Overlay Buttons
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    children: [
                      // Favorite Button
                      GestureDetector(
                        onTap: () => _toggleFavorite(data),
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          child: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border,
                            color: isLiked ? Colors.redAccent : _textMain,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Share Button
                      GestureDetector(
                        onTap: () => _shareSpace(data),
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          child: Icon(
                            Icons.share_outlined,
                            color: _textMain,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['title'] ?? 'Premium Space',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: _textMain,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "KSh $price / day",
                          style: TextStyle(
                            color: _accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _showClaimBottomSheet(context, data),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Book Now",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() => const Center(
    child: Text(
      "No available spaces found",
      style: TextStyle(color: Colors.black26, fontWeight: FontWeight.w500),
    ),
  );

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: _handleListASpace,
      backgroundColor: _textMain,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      label: const Text(
        "LIST SPACE",
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1,
        ),
      ),
      icon: const Icon(Icons.add_rounded, color: Colors.white),
    );
  }

  void _showImagePicker(BuildContext context, LatLng location) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bc) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: _accentColor),
              title: const Text(
                'Pick from Gallery',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => _pickAndNavigate(ImageSource.gallery, location),
            ),
            ListTile(
              leading: Icon(Icons.camera_enhance_rounded, color: _accentColor),
              title: const Text(
                'Capture with Camera',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => _pickAndNavigate(ImageSource.camera, location),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndNavigate(ImageSource src, LatLng loc) async {
    final XFile? file = await _picker.pickImage(source: src, imageQuality: 70);
    if (file != null && mounted) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddSpaceScreen(imagePath: file.path, location: loc),
        ),
      );
    }
  }
}

// ... Rest of the file (MapPickerScreen, SpaceSearchDelegate) remains same
