import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class AddSpaceScreen extends StatefulWidget {
  final String imagePath;

  const AddSpaceScreen({super.key, required this.imagePath});

  @override
  State<AddSpaceScreen> createState() => _AddSpaceScreenState();
}

class _AddSpaceScreenState extends State<AddSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  bool _isUploading = false;

  Future<void> _uploadSpace() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isUploading = true);

      try {
        // 1. Upload Image to Firebase Storage
        File file = File(widget.imagePath);
        String fileName = DateTime.now().millisecondsSinceEpoch.toString();
        Reference storageRef = FirebaseStorage.instance.ref().child('space_images/$fileName.jpg');
        
        UploadTask uploadTask = storageRef.putFile(file);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();

        // 2. Save Details to Firestore
        await FirebaseFirestore.instance.collection('spaces').add({
          'name': _nameController.text,
          'price': _priceController.text,
          'location': _locationController.text,
          'image': downloadUrl,
          'createdAt': Timestamp.now(),
        });

        if (mounted) {
          Navigator.pop(context); // Go back to Home Screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(backgroundColor: Colors.green, content: Text("Space Listed Successfully!")),
          );
        }
      } catch (e) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("List Your Space"),
        backgroundColor: Colors.indigoAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Preview of the photo taken
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(File(widget.imagePath), height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Property Name (e.g. Cozy Studio)', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price (e.g. 25,000)', border: OutlineInputBorder(), prefixText: 'KSh '),
                keyboardType: TextInputType.number,
                validator: (val) => val!.isEmpty ? 'Enter a price' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location (e.g. Nairobi, Kilimani)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)),
                validator: (val) => val!.isEmpty ? 'Enter a location' : null,
              ),
              const SizedBox(height: 30),
              _isUploading 
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigoAccent),
                      onPressed: _uploadSpace,
                      child: const Text("Post Space", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}