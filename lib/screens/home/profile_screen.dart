import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isProcessing = false;

  // --- REUSABLE SNACKBAR ---
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- 1. PASSWORD RESET LOGIC ---
  void _handlePasswordReset(String email) async {
    setState(() => _isProcessing = true);
    try {
      await context.read<AuthenticationBloc>().userRepository.resetPassword(
        email,
      );

      _showSuccessDialog(
        "Check Your Email",
        "A password reset link has been sent to $email. Please follow the instructions to secure your account.",
      );
    } catch (e) {
      _showSnackBar("Failed to send reset email.", isError: true);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // --- 2. ACCOUNT DETAILS UPDATE ---
  void _showAccountDetails(MyUser user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phoneNumber);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Edit Profile",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: nameController,
                decoration: _inputStyle("Full Name", Icons.person_outline),
                validator: (val) =>
                    val!.isEmpty ? "Name cannot be empty" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputStyle("Phone Number", Icons.phone_outlined),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigoAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      setState(() => _isProcessing = true);
                      try {
                        MyUser updatedUser = user.copyWith(
                          name: nameController.text.trim(),
                          phoneNumber: phoneController.text.trim(),
                        );
                        await context
                            .read<AuthenticationBloc>()
                            .userRepository
                            .setUserData(updatedUser);
                        _showSnackBar("Profile updated successfully!");
                      } catch (e) {
                        _showSnackBar("Update failed", isError: true);
                      } finally {
                        setState(() => _isProcessing = false);
                      }
                    }
                  },
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
    );
  }

  // --- 3. IMAGE PICKER & STORAGE ---
  Future<void> _pickAndUploadImage(ImageSource source, String userId) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 50,
      maxWidth: 400,
    );

    if (image == null) return;

    setState(() => _isProcessing = true);
    try {
      File file = File(image.path);
      Reference ref = FirebaseStorage.instance
          .ref()
          .child('user_profiles')
          .child('$userId.jpg');
      await ref.putFile(file);
      String downloadUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'picture': downloadUrl,
      });
      _showSnackBar("Photo updated!");
    } catch (e) {
      _showSnackBar("Upload failed", isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showImageSourceSheet(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadImage(ImageSource.gallery, userId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadImage(ImageSource.camera, userId);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _sectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.indigoAccent,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.grey[50],
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey[200]!), // FIXED: borderSide -> side
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.indigoAccent, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 12))
            : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey,
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "U";
    List<String> parts = name.trim().split(" ");
    return parts.length > 1
        ? (parts[0][0] + parts[1][0]).toUpperCase()
        : parts[0][0].toUpperCase();
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Got it"),
          ),
        ],
      ),
    );
  }

  void _showChatBox() => _showSnackBar("Support chat is coming soon!");
  void _showAboutDialog() => showAboutDialog(
    context: context,
    applicationName: "SpaceShare",
    applicationVersion: "1.0.4",
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text(
              "My Profile",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.settings_outlined, color: Colors.black),
              ),
            ],
          ),
          body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state.user == null || state.user == MyUser.empty) {
                return _buildShimmerLoading();
              }
              final user = state.user!;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildProfileHeader(user),
                    const SizedBox(height: 35),
                    _sectionHeader("ACCOUNT SETTINGS"),
                    _settingsTile(
                      icon: Icons.person_outline,
                      title: "Personal Information",
                      subtitle: "Name, phone, and email",
                      onTap: () => _showAccountDetails(user),
                    ),
                    _settingsTile(
                      icon: Icons.shield_outlined,
                      title: "Password & Security",
                      subtitle: "Update your password via email",
                      onTap: () => _handlePasswordReset(user.email),
                    ),
                    const SizedBox(height: 25),
                    _sectionHeader("SUPPORT"),
                    _settingsTile(
                      icon: Icons.help_outline,
                      title: "Help Center",
                      onTap: _showChatBox,
                    ),
                    _settingsTile(
                      icon: Icons.info_outline,
                      title: "About SpaceShare",
                      onTap: _showAboutDialog,
                    ),
                    const SizedBox(height: 40),
                    _buildSignOutButton(),
                    const SizedBox(height: 20),
                    Text(
                      "Version 1.0.4",
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ),
        if (_isProcessing)
          Container(
            color: Colors.black26,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.indigoAccent),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileHeader(MyUser user) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.indigoAccent.withOpacity(0.2),
                  width: 4,
                ),
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey[100],
                backgroundImage:
                    (user.picture != null && user.picture!.isNotEmpty)
                    ? NetworkImage(user.picture!)
                    : null,
                child: (user.picture == null || user.picture!.isEmpty)
                    ? Text(
                        _getInitials(user.name),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigoAccent,
                        ),
                      )
                    : null,
              ),
            ),
            GestureDetector(
              onTap: () => _showImageSourceSheet(context, user.userId),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.indigoAccent,
                child: Icon(Icons.camera_alt, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          user.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          user.email,
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSignOutButton() {
    return InkWell(
      onTap: () =>
          context.read<AuthenticationBloc>().add(const SignOutRequired()),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.red.withOpacity(0.1)),
        ),
        child: const Center(
          child: Text(
            "Sign Out",
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(radius: 60),
            const SizedBox(height: 20),
            Container(
              height: 25,
              width: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 15,
              width: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
