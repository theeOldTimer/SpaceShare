import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'space_details_screen.dart';

class SpaceMapScreen extends StatefulWidget {
  final List<Map<String, dynamic>> spaces;
  final LatLng initialPosition;

  const SpaceMapScreen({
    super.key,
    required this.spaces,
    required this.initialPosition,
  });

  @override
  State<SpaceMapScreen> createState() => _SpaceMapScreenState();
}

class _SpaceMapScreenState extends State<SpaceMapScreen> {
  late GoogleMapController _mapController;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  // Modern Palette
  final Color primaryNavy = const Color(0xFF1A237E);
  final Color darkText = const Color(0xFF263238);

  // Filters spaces with valid coordinates
  List<Map<String, dynamic>> get _validSpaces =>
      widget.spaces.where((s) => s['lat'] != null && s['lng'] != null).toList();

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _moveCamera(int index) {
    if (_validSpaces.isEmpty) return;
    var space = _validSpaces[index];
    _mapController.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(
          (space['lat'] as num).toDouble(),
          (space['lng'] as num).toDouble(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Explore Nearby",
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: Color(0xFF263238),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white.withValues(
          alpha: 0.9,
        ), // FIXED: withValues
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: widget.initialPosition,
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: _validSpaces.map((s) {
              return Marker(
                markerId: MarkerId(
                  s['id']?.toString() ?? DateTime.now().toString(),
                ),
                position: LatLng(
                  (s['lat'] as num).toDouble(),
                  (s['lng'] as num).toDouble(),
                ),
                onTap: () {
                  int index = _validSpaces.indexOf(s);
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                },
                infoWindow: InfoWindow(
                  title: s['name'] ?? 'Space',
                  snippet: "KSh ${s['price'] ?? '0'} / day",
                ),
              );
            }).toSet(),
          ),

          // Bottom Preview Carousel
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 140,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _validSpaces.length,
                onPageChanged: (int index) {
                  setState(
                    () => _currentPage = index,
                  ); // FIXED: _currentPage now used
                  _moveCamera(index);
                },
                itemBuilder: (context, index) {
                  final space = _validSpaces[index];
                  // Added subtle scaling effect using _currentPage
                  double scale = _currentPage == index ? 1.0 : 0.9;
                  return Transform.scale(
                    scale: scale,
                    child: _buildSpaceCard(space),
                  );
                },
              ),
            ),
          ),

          // My Location Button
          Positioned(
            right: 20,
            bottom: 180,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              foregroundColor: primaryNavy,
              elevation: 4,
              // FIXED: Correct shadow handling for modern Flutter
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onPressed: () {
                _mapController.animateCamera(
                  CameraUpdate.newLatLng(widget.initialPosition),
                );
              },
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpaceCard(Map<String, dynamic> space) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SpaceDetailsScreen(spaceData: space),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1), // FIXED: withValues
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(24),
              ),
              child: Image.network(
                space['image'] ?? '',
                width: 110,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, _, __) => Container(
                  width: 110,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      space['name'] ?? 'Space',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: darkText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "KSh ${space['price'] ?? '0'} / day",
                      style: TextStyle(
                        color: primaryNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 18,
                        ),
                        const Text(
                          " 4.8",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          "Details",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
