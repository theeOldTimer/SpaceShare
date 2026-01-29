import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';
// Ensure this import points to your property model file
import '../models/property.dart';

class CreatePropertyScreen extends StatefulWidget {
  const CreatePropertyScreen({super.key});

  @override
  State<CreatePropertyScreen> createState() => _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends State<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers matching your Property Model
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedType = "Office"; // Default type

  final List<String> _propertyTypes = [
    "Office",
    "Studio",
    "Warehouse",
    "Apartment",
    "Shop",
  ];

  List<XFile> _selectedImages = [];
  bool _isSaving = false;

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  Future<List<String>> _uploadImages(String propertyId) async {
    List<String> urls = [];
    for (var i = 0; i < _selectedImages.length; i++) {
      File file = File(_selectedImages[i].path);
      Reference ref = FirebaseStorage.instance
          .ref()
          .child('properties')
          .child(propertyId)
          .child('image_$i.jpg');
      await ref.putFile(file);
      String url = await ref.getDownloadURL();
      urls.add(url);
    }
    return urls;
  }

  void _saveProperty() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImages.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please add at least one image")),
        );
        return;
      }

      setState(() => _isSaving = true);
      try {
        final userId = context.read<AuthenticationBloc>().state.user!.userId;
        final propertyId = const Uuid().v4();

        // 1. Upload Images
        List<String> imageUrls = await _uploadImages(propertyId);

        // 2. Create Property Object matching your Model
        Property newProperty = Property(
          propertyId: propertyId,
          ownerId: userId,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          type: _selectedType,
          price: double.parse(_priceController.text.trim()),
          location: _locationController.text.trim(),
          imageUrls: imageUrls,
          isAvailable: true,
          views: 0,
          createdAt: DateTime.now(),
        );

        // 3. Save to Firestore via Repository
        await context.read<AuthenticationBloc>().userRepository.createProperty(
          newProperty,
        );

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Property listed successfully!")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "List a Space",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isSaving
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text("Uploading Listing..."),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageSection(),
                    const SizedBox(height: 25),

                    _buildLabel("Property Name"),
                    _buildTextField(
                      _nameController,
                      "e.g. Modern Creative Studio",
                      Icons.business,
                    ),

                    const SizedBox(height: 15),
                    _buildLabel("Location"),
                    _buildTextField(
                      _locationController,
                      "e.g. Nairobi, Kenya",
                      Icons.location_on_outlined,
                    ),

                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Type"),
                              _buildTypeDropdown(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Price per Day"),
                              _buildTextField(
                                _priceController,
                                "0.00",
                                Icons.attach_money,
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),
                    _buildLabel("Description"),
                    _buildTextField(
                      _descriptionController,
                      "Tell us about the space...",
                      Icons.description_outlined,
                      maxLines: 4,
                    ),

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigoAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _saveProperty,
                        child: const Text(
                          "Post Listing",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    int maxLines = 1,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (val) => val!.isEmpty ? "Required" : null,
    );
  }

  Widget _buildTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedType,
          isExpanded: true,
          items: _propertyTypes
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (val) => setState(() => _selectedType = val!),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        _selectedImages.isEmpty
            ? GestureDetector(
                onTap: _pickImages,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.indigoAccent.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.indigoAccent.withOpacity(0.2),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: Colors.indigoAccent,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Add Property Photos",
                        style: TextStyle(color: Colors.indigoAccent),
                      ),
                    ],
                  ),
                ),
              )
            : SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (ctx, i) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_selectedImages[i].path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
        if (_selectedImages.isNotEmpty)
          TextButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.add),
            label: const Text("Add More"),
          ),
      ],
    );
  }
}
