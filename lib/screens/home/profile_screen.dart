import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

// REPLICATED COLOR VARIABLES - Updated to High-Contrast Blue
const Color _primaryBlue = Color(0xFF1E88E5);
const Color _backgroundColor = Color(0xFFF8F9FA);
const Color _textPrimary = Color(0xFF1A1A1A);
const Color _textSecondary = Color(0xFF636E72);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isProcessing = false;
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- REUSABLE SNACKBAR ---
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isError ? Colors.redAccent : _primaryBlue,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  // --- 1. SUPABASE PASSWORD RESET ---
  void _handlePasswordReset(String email) async {
    setState(() => _isProcessing = true);
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      _showSuccessDialog(
        "Check Your Email",
        "A password reset link has been sent to $email. Please follow the link to reset your password.",
      );
    } catch (e) {
      _showSnackBar(
        "Failed to send reset email: ${e.toString()}",
        isError: true,
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // --- 2. IMAGE PICKER & SUPABASE STORAGE ---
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
      final file = File(image.path);
      final String filePath = '$userId/avatar.jpg';

      // Ensure the bucket name matches your Supabase Storage dashboard (usually 'profiles' or 'avatars')
      await _supabase.storage
          .from('profiles')
          .upload(filePath, file, fileOptions: const FileOptions(upsert: true));

      final String downloadUrl = _supabase.storage
          .from('profiles')
          .getPublicUrl(filePath);

      final timestampedUrl =
          '$downloadUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      // UPDATED: Matches your JSON structure (avatar_url and id)
      await _supabase
          .from('profiles')
          .update({'avatar_url': timestampedUrl})
          .eq('id', userId);

      if (mounted) {
        context.read<AuthenticationBloc>().add(
          AuthenticationUserChanged(
            (context.read<AuthenticationBloc>().state.user!).copyWith(
              picture: timestampedUrl,
            ),
          ),
        );
      }

      _showSnackBar("Profile photo updated!");
    } catch (e) {
      debugPrint("Storage Error: $e");
      _showSnackBar("Upload failed: Check bucket permissions", isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // --- 3. ACCOUNT DETAILS UPDATE (MODAL) ---
  void _showAccountDetails(MyUser user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phoneNumber);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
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
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                "Edit Profile",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: nameController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputStyle("Full Name", Icons.person_outline),
                validator: (val) =>
                    val!.isEmpty ? "Name cannot be empty" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: phoneController,
                style: const TextStyle(color: _textPrimary),
                keyboardType: TextInputType.phone,
                decoration: _inputStyle("Phone Number", Icons.phone_outlined),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      setState(() => _isProcessing = true);
                      try {
                        final updatedName = nameController.text.trim();
                        final updatedPhone = phoneController.text.trim();

                        // UPDATED: Matches your JSON structure (full_name, phone, and id)
                        await _supabase
                            .from('profiles')
                            .update({
                              'full_name': updatedName,
                              'phone': updatedPhone,
                            })
                            .eq('id', user.userId);

                        if (mounted) {
                          context.read<AuthenticationBloc>().add(
                            AuthenticationUserChanged(
                              user.copyWith(
                                name: updatedName,
                                phoneNumber: updatedPhone,
                              ),
                            ),
                          );
                        }
                        _showSnackBar("Profile updated!");
                      } catch (e) {
                        debugPrint("Update Error: $e");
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

  // --- UI HELPER METHODS ---

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textSecondary),
      prefixIcon: Icon(icon, size: 20, color: _primaryBlue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: _textSecondary.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: _textSecondary.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _primaryBlue, width: 1.5),
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: _primaryBlue),
              title: const Text(
                'Gallery',
                style: TextStyle(color: _textPrimary),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadImage(ImageSource.gallery, userId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: _primaryBlue),
              title: const Text(
                'Camera',
                style: TextStyle(color: _textPrimary),
              ),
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

  Widget _sectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _primaryBlue,
            letterSpacing: 1.5,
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
    Color? color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _textSecondary.withOpacity(0.1)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Icon(icon, color: color ?? _primaryBlue, size: 24),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: _textSecondary),
              )
            : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: _textSecondary,
        ),
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _backgroundColor,
        title: Text(title, style: const TextStyle(color: _textPrimary)),
        content: Text(message, style: const TextStyle(color: _textSecondary)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Got it", style: TextStyle(color: _primaryBlue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: _backgroundColor,
          appBar: AppBar(
            title: const Text(
              "Profile",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _textPrimary,
                letterSpacing: 1,
              ),
            ),
            centerTitle: true,
            backgroundColor: _backgroundColor,
            elevation: 0,
            iconTheme: const IconThemeData(color: _textPrimary),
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
                    const SizedBox(height: 40),
                    _sectionHeader("ACCOUNT SETTINGS"),
                    _settingsTile(
                      icon: Icons.person_outline,
                      title: "Personal Information",
                      subtitle: "Name, phone, and email",
                      onTap: () => _showAccountDetails(user),
                    ),
                    _settingsTile(
                      icon: Icons.lock_reset_rounded,
                      title: "Security",
                      subtitle: "Reset password via email",
                      onTap: () => _handlePasswordReset(user.email),
                    ),
                    _sectionHeader("SUPPORT & LEGAL"),
                    _settingsTile(
                      icon: Icons.help_center_outlined,
                      title: "Help Center",
                      onTap: () =>
                          _showSnackBar("Support chat is coming soon!"),
                    ),
                    _settingsTile(
                      icon: Icons.info_outline,
                      title: "About SpaceShare",
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: "SpaceShare",
                        applicationVersion: "1.0.4",
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildSignOutButton(),
                    const SizedBox(height: 20),
                    const Text(
                      "Version 1.0.4",
                      style: TextStyle(color: _textSecondary, fontSize: 12),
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
            color: Colors.white70,
            child: const Center(
              child: CircularProgressIndicator(color: _primaryBlue),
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
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _primaryBlue, width: 2),
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage:
                    (user.picture != null && user.picture!.isNotEmpty)
                    ? NetworkImage(user.picture!)
                    : null,
                child: (user.picture == null || user.picture!.isEmpty)
                    ? Text(
                        user.name.isNotEmpty
                            ? user.name.substring(0, 1).toUpperCase()
                            : "?",
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: _primaryBlue,
                        ),
                      )
                    : null,
              ),
            ),
            GestureDetector(
              onTap: () => _showImageSourceSheet(context, user.userId),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: _primaryBlue,
                child: Icon(Icons.edit, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          user.name,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: const TextStyle(color: _textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSignOutButton() {
    return InkWell(
      onTap: () =>
          context.read<AuthenticationBloc>().add(const SignOutRequired()),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
        ),
        child: const Center(
          child: Text(
            "Sign Out",
            style: TextStyle(
              color: Colors.redAccent,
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
            const SizedBox(height: 40),
            ...List.generate(
              3,
              (i) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
