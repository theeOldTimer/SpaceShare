import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

class AddSpaceScreen extends StatefulWidget {
  final String imagePath;
  final LatLng? location; // Added to receive location from HomeScreen

  const AddSpaceScreen({
    super.key,
    required this.imagePath,
    this.location, // Made optional so it doesn't break other flows
  });

  @override
  State<AddSpaceScreen> createState() => _AddSpaceScreenState();
}

class _AddSpaceScreenState extends State<AddSpaceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Colors
  final Color _primaryBlue = const Color(0xFF1E88E5);
  final Color _backgroundColor = const Color(0xFFF8F9FA);
  final Color _textPrimary = const Color(0xFF1A1A1A);
  final Color _textSecondary = const Color(0xFF636E72);

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // State Variables
  String _selectedType = 'Office';
  LatLng? _selectedLocation;
  bool _isUploading = false;
  bool _isGettingLocation = false;
  double _uploadProgress = 0;

  final SupabaseClient _supabase = Supabase.instance.client;

  final List<String> _propertyTypes = [
    'Office',
    'Studio',
    'Warehouse',
    'Meeting Room',
    'Apartments',
    'Villas',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize the selected location if passed from the previous screen
    _selectedLocation = widget.location;
  }

  InputDecoration _buildInputDecoration(
    String label, {
    IconData? icon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null
          ? Icon(icon, color: _primaryBlue, size: 22)
          : null,
      prefixText: prefixText,
      prefixStyle: const TextStyle(color: Colors.black, fontSize: 16),
      labelStyle: TextStyle(color: _textSecondary, fontSize: 14),
      floatingLabelStyle: TextStyle(color: _primaryBlue),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _primaryBlue, width: 2),
      ),
    );
  }

  Future<void> _openMapPicker() async {
    setState(() => _isGettingLocation = true);

    try {
      LatLng initialPos;

      if (_selectedLocation != null) {
        initialPos = _selectedLocation!;
      } else {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) throw 'Location services are disabled.';

        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied)
            throw 'Permission denied.';
        }

        Position position = await Geolocator.getCurrentPosition();
        initialPos = LatLng(position.latitude, position.longitude);
      }

      if (!mounted) return;

      final LatLng? result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MapSelectionPage(initialLocation: initialPos),
        ),
      );

      if (result != null) {
        setState(() => _selectedLocation = result);
      }
    } catch (e) {
      _showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _uploadSpace() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLocation == null) {
      _showSnackBar(
        "Please select the space location on the map",
        isError: true,
      );
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) {
      _showSnackBar("Session expired. Please log in again.", isError: true);
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.1;
    });

    try {
      final File file = File(widget.imagePath);
      final String fileName =
          'space_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String storagePath = '${user.id}/$fileName';

      await _supabase.storage
          .from('space-images')
          .upload(
            storagePath,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      setState(() => _uploadProgress = 0.5);

      final String publicUrl = _supabase.storage
          .from('space-images')
          .getPublicUrl(storagePath);

      final Map<String, dynamic> spaceData = {
        'owner_id': user.id,
        'title': _nameController.text.trim(),
        'description': _descController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'image_url': publicUrl,
        'category': _selectedType,
        'latitude': _selectedLocation!.latitude,
        'longitude': _selectedLocation!.longitude,
        'location': "Pinned Location",
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('spaces').insert(spaceData);

      setState(() => _uploadProgress = 1.0);

      if (mounted) {
        setState(() => _isUploading = false);
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        _showSnackBar("Upload Failed: $e", isError: true);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "🚀 Success!",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        content: const Text(
          "Your space is now live.",
          style: TextStyle(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              "Done",
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.redAccent : _primaryBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text(
          "NEW LISTING",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2,
            fontSize: 18,
          ),
        ),
        backgroundColor: _primaryBlue,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      image: DecorationImage(
                        image: FileImage(File(widget.imagePath)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "Space Details",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.black),
                    decoration: _buildInputDecoration(
                      'Listing Title',
                      icon: Icons.title_rounded,
                    ),
                    validator: (val) => val!.isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField(
                    value: _selectedType,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    items: _propertyTypes
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedType = val as String),
                    decoration: _buildInputDecoration(
                      'Space Category',
                      icon: Icons.category_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    style: const TextStyle(color: Colors.black),
                    keyboardType: TextInputType.number,
                    decoration: _buildInputDecoration(
                      'Price (Daily)',
                      icon: Icons.payments_rounded,
                      prefixText: 'KSh ',
                    ),
                    validator: (val) => val!.isEmpty ? 'Enter a price' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    style: const TextStyle(color: Colors.black),
                    maxLines: 3,
                    decoration: _buildInputDecoration(
                      'Description',
                      icon: Icons.description_rounded,
                    ),
                    validator: (val) =>
                        val!.isEmpty ? 'Enter a description' : null,
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "Location",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _isGettingLocation ? null : _openMapPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _selectedLocation != null
                              ? _primaryBlue
                              : const Color(0xFFE0E0E0),
                          width: _selectedLocation != null ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          _isGettingLocation
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1E88E5),
                                  ),
                                )
                              : Icon(Icons.map_outlined, color: _primaryBlue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _isGettingLocation
                                  ? "Fetching GPS..."
                                  : (_selectedLocation == null
                                        ? "Tap to select location on map"
                                        : "Location Pinned: ${_selectedLocation!.latitude.toStringAsFixed(4)}, ${_selectedLocation!.longitude.toStringAsFixed(4)}"),
                              style: TextStyle(
                                color: _selectedLocation == null
                                    ? _textSecondary
                                    : Colors.black,
                                fontWeight: _selectedLocation == null
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                          ),
                          if (_selectedLocation != null && !_isGettingLocation)
                            const Icon(Icons.check_circle, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isUploading ? null : _uploadSpace,
                      child: const Text(
                        "Post Listing",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
          if (_isUploading)
            Container(
              color: Colors.white.withOpacity(0.9),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      value: _uploadProgress,
                      color: _primaryBlue,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Uploading... ${(_uploadProgress * 100).toInt()}%",
                      style: TextStyle(
                        color: _textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MapSelectionPage extends StatefulWidget {
  final LatLng initialLocation;
  const MapSelectionPage({super.key, required this.initialLocation});

  @override
  State<MapSelectionPage> createState() => _MapSelectionPageState();
}

class _MapSelectionPageState extends State<MapSelectionPage> {
  late LatLng _currentCenter;

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialLocation;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "PIN SPACE LOCATION",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, size: 28),
            onPressed: () => Navigator.pop(context, _currentCenter),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentCenter,
              zoom: 16,
            ),
            onCameraMove: (pos) => _currentCenter = pos.target,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 38),
              child: Icon(Icons.location_on, color: Colors.redAccent, size: 50),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Move the map to align the pin with your space, then tap the checkmark.",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
