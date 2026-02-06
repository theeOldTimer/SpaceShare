import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreatePropertyScreen extends StatefulWidget {
  const CreatePropertyScreen({super.key});

  @override
  State<CreatePropertyScreen> createState() => _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends State<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Consistent High-Contrast Blue Theme
  final Color _accentColor = const Color(0xFF1E88E5);
  final Color _bgLight = Colors.white;
  final Color _textMain = const Color(0xFF1A1A1A);
  final Color _textSecondary = Colors.black54;
  final Color _fieldFill = const Color(0xFFF8F9FA);

  // Controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedType = "Office";

  final List<String> _propertyTypes = [
    "Office",
    "Studio",
    "Warehouse",
    "Apartment",
    "Shop",
  ];
  final List<XFile> _selectedImages = [];
  bool _isSaving = false;

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _textSecondary, fontSize: 14),
      prefixIcon: Icon(icon, size: 20, color: _accentColor),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _accentColor, width: 1.5),
      ),
    );
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    try {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() => _selectedImages.addAll(images));
      }
    } catch (e) {
      _showSnackBar("Failed to pick images", isError: true);
    }
  }

  Future<List<String>> _uploadImagesToSupabase(String propertyId) async {
    List<String> urls = [];
    for (var i = 0; i < _selectedImages.length; i++) {
      final file = File(_selectedImages[i].path);
      final fileName = 'img_${DateTime.now().microsecondsSinceEpoch}_$i.jpg';
      final filePath =
          '${_supabase.auth.currentUser!.id}/$propertyId/$fileName';

      await _supabase.storage.from('space-images').upload(filePath, file);
      final String publicUrl = _supabase.storage
          .from('space-images')
          .getPublicUrl(filePath);
      urls.add(publicUrl);
    }
    return urls;
  }

  void _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      _showSnackBar("Please add at least one image", isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception("User not authenticated");

      final String propertyId = 'prop_${DateTime.now().millisecondsSinceEpoch}';
      List<String> imageUrls = await _uploadImagesToSupabase(propertyId);

      final Map<String, dynamic> propertyData = {
        'id': propertyId,
        'owner_id': user.id,
        'title': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': int.tryParse(_priceController.text.trim()) ?? 0,
        'image_url': imageUrls.first,
        'category': _selectedType,
        'location': _locationController.text.trim(),
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('spaces').insert(propertyData);

      if (mounted) {
        Navigator.pop(context);
        _showSnackBar("Property listed successfully!");
      }
    } catch (e) {
      _showSnackBar("Error: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : _accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        title: Text(
          "LIST A SPACE",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2,
            fontSize: 18,
          ),
        ),
        backgroundColor: _accentColor,
        elevation: 2,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [_buildForm(), if (_isSaving) _buildLoadingOverlay()],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.white.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _accentColor),
            const SizedBox(height: 20),
            Text(
              "Publishing space...",
              style: TextStyle(color: _textMain, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(),
            const SizedBox(height: 32),
            _buildSectionHeader("Basic Information"),
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: _textMain),
              decoration: _buildInputDecoration(
                "Property Name",
                Icons.business_rounded,
              ),
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              style: TextStyle(color: _textMain),
              decoration: _buildInputDecoration(
                "Location (City/Area)",
                Icons.location_on_rounded,
              ),
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTypeDropdown()),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    style: TextStyle(color: _textMain),
                    keyboardType: TextInputType.number,
                    decoration: _buildInputDecoration(
                      "Price / Day",
                      Icons.payments_rounded,
                    ),
                    validator: (val) => val!.isEmpty ? "Required" : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSectionHeader("Description"),
            TextFormField(
              controller: _descriptionController,
              style: TextStyle(color: _textMain),
              maxLines: 4,
              decoration: _buildInputDecoration(
                "Describe amenities, rules, etc.",
                Icons.notes_rounded,
              ),
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 40),
            _buildSubmitButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12, left: 4),
    child: Text(
      title.toUpperCase(),
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: _textSecondary,
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _buildTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedType,
          isExpanded: true,
          dropdownColor: Colors.white,
          style: TextStyle(
            color: _textMain,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          items: _propertyTypes
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: (val) => setState(() => _selectedType = val!),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Gallery"),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _selectedImages.length + 1,
            itemBuilder: (ctx, i) {
              if (i == _selectedImages.length) {
                return _buildAddImageButton();
              }
              return _buildImageThumbnail(i);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddImageButton() {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: _fieldFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _accentColor.withOpacity(0.2),
            width: 1.5,
            style: BorderStyle.solid,
          ),
        ),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: _accentColor,
          size: 30,
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(int index) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(_selectedImages[index].path),
                width: 110,
                height: 110,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => setState(() => _selectedImages.removeAt(index)),
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.white.withOpacity(0.9),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: _accentColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: _isSaving ? null : _saveProperty,
        child: const Text(
          "PUBLISH LISTING",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
