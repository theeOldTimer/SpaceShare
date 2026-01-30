import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddSpaceScreen extends StatefulWidget {
  final String imagePath;

  const AddSpaceScreen({super.key, required this.imagePath});

  @override
  State<AddSpaceScreen> createState() => _AddSpaceScreenState();
}

class _AddSpaceScreenState extends State<AddSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  GoogleMapController? _mapController;

  // Colors - Consistent with our New Theme
  final Color _primaryIndigo = const Color(0xFF3F51B5);
  final Color _backgroundColor = const Color(0xFFF8F9FA);
  final Color _textPrimary = const Color(0xFF2D3436);
  final Color _textSecondary = const Color(0xFF636E72);

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // State Variables
  String _selectedType = 'Office';
  LatLng _selectedLocation = const LatLng(-1.286389, 36.817223);
  bool _isUploading = false;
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

  InputDecoration _buildInputDecoration(
    String label, {
    IconData? icon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null
          ? Icon(icon, color: _primaryIndigo, size: 22)
          : null,
      prefixText: prefixText,
      prefixStyle: TextStyle(color: _textPrimary, fontSize: 16),
      labelStyle: TextStyle(color: _textSecondary, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _primaryIndigo, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  Future<void> _uploadSpace() async {
    if (!_formKey.currentState!.validate()) return;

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
        'price': int.tryParse(_priceController.text.trim()) ?? 0,
        'image_url': publicUrl,
        'category': _selectedType,
        'latitude': _selectedLocation.latitude,
        'longitude': _selectedLocation.longitude,
        'location': "Nairobi, Kenya",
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
        _showSnackBar("Upload Failed. Please try again.", isError: true);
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
        title: Text(
          "🚀 Success!",
          style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Your space is now live.",
          style: TextStyle(color: _textSecondary),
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
                color: _primaryIndigo,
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
        backgroundColor: isError ? Colors.redAccent : _primaryIndigo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          "New Listing",
          style: TextStyle(fontWeight: FontWeight.w800, color: _textPrimary),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: _textPrimary),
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
                  // Image Preview Card
                  Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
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
                    style: TextStyle(color: _textPrimary),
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
                    style: TextStyle(color: _textPrimary),
                    items: _propertyTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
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
                    style: TextStyle(color: _textPrimary),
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
                    style: TextStyle(color: _textPrimary),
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
                    "Pin Location",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _selectedLocation,
                              zoom: 15,
                            ),
                            onMapCreated: (controller) =>
                                _mapController = controller,
                            myLocationEnabled: true,
                            zoomControlsEnabled: false,
                            onCameraMove: (position) =>
                                _selectedLocation = position.target,
                          ),
                          const IgnorePointer(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 35),
                                child: Icon(
                                  Icons.location_on,
                                  size: 45,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryIndigo,
                        elevation: 4,
                        shadowColor: _primaryIndigo.withOpacity(0.4),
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
                      color: _primaryIndigo,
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
