import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'space_details_screen.dart'; // Ensure this import matches your file structure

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

  // Professional Indigo Palette
  final Color primaryIndigo = const Color(0xFF5C6BC0);
  final Color accentIndigo = const Color(0xFF3949AB);

  // Filtered list to ensure valid coordinates
  List<Map<String, dynamic>> get _validSpaces =>
      widget.spaces.where((s) => s['lat'] != null && s['lng'] != null).toList();

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  // Move camera when a card is swiped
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
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        centerTitle: true,
        backgroundColor: Colors.white.withOpacity(0.9),
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: Stack(
        children: [
          // 1. THE MAP
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: widget.initialPosition,
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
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
                // Use the Indigo theme for info window logic if needed
                infoWindow: InfoWindow(
                  title: s['name'] ?? s['title'] ?? 'Space',
                  snippet: "KSh ${s['price']} / day",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SpaceDetailsScreen(spaceData: s),
                    ),
                  ),
                ),
              );
            }).toSet(),
          ),

          // 2. BOTTOM PREVIEW CAROUSEL
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 130, // Increased height slightly for better spacing
              child: PageView.builder(
                controller: _pageController,
                itemCount: _validSpaces.length,
                onPageChanged: (int index) {
                  setState(() => _currentPage = index);
                  _moveCamera(index);
                },
                itemBuilder: (context, index) {
                  final space = _validSpaces[index];
                  return _buildSpaceCard(space);
                },
              ),
            ),
          ),

          // Floating Action Button for Current Location
          Positioned(
            right: 20,
            bottom: 170,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              foregroundColor: accentIndigo,
              elevation: 4,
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
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Space Image
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(20),
              ),
              child: Image.network(
                space['image'] ?? '',
                width: 110,
                height: 130,
                fit: BoxFit.cover,
                errorBuilder: (context, _, __) => Container(
                  width: 110,
                  color: Colors.grey[100],
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
            // Space Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      space['name'] ?? space['title'] ?? 'Space',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: -0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "KSh ${space['price']} / day",
                      style: TextStyle(
                        color: accentIndigo,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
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
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primaryIndigo.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "View Details",
                            style: TextStyle(
                              fontSize: 11,
                              color: accentIndigo,
                              fontWeight: FontWeight.bold,
                            ),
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
