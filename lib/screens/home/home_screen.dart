import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';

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

  // Theme Constants
  final Color _primaryIndigo = Colors.indigo;
  final Color _bgLight = const Color(0xFFF8F9FA);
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
    setState(() {
      if (_selectedCategory != "All") {
        _spacesStream = supabase
            .from('spaces')
            .stream(primaryKey: ['id'])
            .eq('category', _selectedCategory)
            .order('created_at', ascending: false);
      } else {
        _spacesStream = supabase
            .from('spaces')
            .stream(primaryKey: ['id'])
            .order('created_at', ascending: false);
      }
    });
  }

  Future<void> _handleRefresh() async {
    _initStream();
  }

  void _shareSpace(Map<String, dynamic> data) {
    final String title = data['title'] ?? 'Premium Space';
    final String price = data['price']?.toString() ?? "0";

    Share.share(
      'Check out this amazing space: $title\nPrice: KSh $price / day\nFind more on SpaceShare!',
      subject: 'Look at this space!',
    );
  }

  void _handleListASpace() {
    _showImagePicker(context);
  }

  void _toggleFavorite(Map<String, dynamic> space) {
    setState(() {
      final id = space['id']?.toString() ?? space['title'] ?? 'unknown';
      final idx = favoriteSpaces.indexWhere(
        (e) => (e['id']?.toString() ?? e['title']) == id,
      );
      idx >= 0 ? favoriteSpaces.removeAt(idx) : favoriteSpaces.add(space);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        primaryColor: Colors.indigo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo,
        ),
      ),
      child: BlocBuilder<AuthenticationBloc, AuthenticationState>(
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
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "Error loading spaces: ${snapshot.error}",
                          ),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: _primaryIndigo,
                          ),
                        );
                      }

                      _currentSpacesList = snapshot.data ?? [];
                      if (_currentSpacesList.isEmpty) return _buildEmptyState();

                      return RefreshIndicator(
                        color: _primaryIndigo,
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
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: _primaryIndigo,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Text(
        "SPACESHARE",
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 4,
          fontSize: 18,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () => showSearch(
            context: context,
            delegate: SpaceSearchDelegate(
              allSpaces: _currentSpacesList,
              favoriteSpaces: favoriteSpaces,
              onFavoriteToggle: _toggleFavorite,
              buildCard: _spaceCard,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.grid_view_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ActivityScreen()),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "HELLO, ${name.toUpperCase()}",
            style: TextStyle(
              fontSize: 12,
              color: _primaryIndigo,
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
                  color: isSelected ? _primaryIndigo : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? _primaryIndigo : Colors.black12,
                  ),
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
    final String? singleUrl = data['image_url']?.toString();
    final dynamic multiUrl = data['image_urls'];
    String displayImageUrl = 'https://via.placeholder.com/400';

    if (singleUrl != null && singleUrl.isNotEmpty) {
      displayImageUrl = singleUrl;
    } else if (multiUrl != null && multiUrl is List && multiUrl.isNotEmpty) {
      displayImageUrl = multiUrl.first.toString();
    }

    final bool isLiked = favoriteSpaces.any(
      (e) =>
          (e['id']?.toString() ?? e['title']) ==
          (data['id']?.toString() ?? data['title']),
    );

    final String price = data['price']?.toString() ?? "0";
    final String title = data['title'] ?? 'Premium Space';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Hero(
                tag: 'space_img_${data['id']}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: displayImageUrl,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    memCacheWidth: 800, // Optimize memory for itel devices
                    placeholder: (context, url) => Container(
                      height: 240,
                      color: Colors.grey[100],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 240,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: Column(
                  children: [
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                          color: _primaryIndigo,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SpaceDetailsScreen(spaceData: data),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryIndigo,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() => const Center(
    child: Padding(
      padding: EdgeInsets.only(top: 100),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.black12),
          SizedBox(height: 16),
          Text(
            "No available spaces found",
            style: TextStyle(
              color: Colors.black26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: _handleListASpace,
      backgroundColor: _primaryIndigo,
      elevation: 4,
      label: const Text(
        "LIST SPACE",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      icon: const Icon(Icons.add_rounded, color: Colors.white),
    );
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bc) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.photo_library, color: _primaryIndigo),
              title: const Text('Pick from Gallery'),
              onTap: () => _pickAndNavigate(ImageSource.gallery),
            ),
            ListTile(
              leading: Icon(Icons.camera_alt, color: _primaryIndigo),
              title: const Text('Take a Photo'),
              onTap: () => _pickAndNavigate(ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndNavigate(ImageSource src) async {
    final XFile? file = await _picker.pickImage(source: src, imageQuality: 70);
    if (file != null && mounted) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddSpaceScreen(imagePath: file.path)),
      );
    }
  }
}

class SpaceSearchDelegate extends SearchDelegate {
  final List<Map<String, dynamic>> allSpaces;
  final List<Map<String, dynamic>> favoriteSpaces;
  final Function(Map<String, dynamic>) onFavoriteToggle;
  final Widget Function(BuildContext, Map<String, dynamic>) buildCard;

  SpaceSearchDelegate({
    required this.allSpaces,
    required this.favoriteSpaces,
    required this.onFavoriteToggle,
    required this.buildCard,
  });

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.indigo,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white, fontSize: 18),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white70),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.close), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final results = allSpaces
        .where(
          (s) => (s['title'] ?? '').toString().toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();

    if (results.isEmpty) {
      return const Center(child: Text("No spaces match your search."));
    }

    return ListView.builder(
      itemCount: results.length,
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) => buildCard(context, results[index]),
    );
  }
}
