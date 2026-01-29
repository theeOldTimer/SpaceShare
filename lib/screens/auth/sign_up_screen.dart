import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import '../../blocs/authentication_bloc/authentication_bloc.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSignInTap; // Callback to switch tabs

  const SignUpScreen({super.key, required this.onSignInTap});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController(); // ADDED: Phone Controller
  final _formKey = GlobalKey<FormState>();

  bool signUpRequired = false;
  bool obscurePassword = true;
  bool agreedToTerms = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listener: (context, state) {
        setState(() => signUpRequired = false);

        if (state.status == AuthenticationStatus.unauthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.redAccent,
              content: Text("Registration Failed: Please check your details."),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          // Added scroll view to prevent overflow with new field
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(
                    "User Name",
                    Icons.person_outline,
                  ),
                  validator: (val) =>
                      val!.isEmpty ? 'Please enter your name' : null,
                ),
                const SizedBox(height: 15),
                // --- ADDED: PHONE NUMBER FIELD ---
                TextFormField(
                  controller: phoneController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(
                    "Phone Number",
                    Icons.phone_outlined,
                  ),
                  validator: (val) =>
                      val!.isEmpty ? 'Please enter your phone number' : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration("Email", Icons.email_outlined),
                  validator: (val) =>
                      val!.isEmpty ? 'Please enter email' : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration("Password", Icons.lock_outline)
                      .copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => obscurePassword = !obscurePassword,
                          ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                  validator: (val) => val!.length < 6 ? 'Min 6 chars' : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: obscurePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(
                    "Confirm Password",
                    Icons.lock_reset_outlined,
                  ),
                  validator: (val) => val != passwordController.text
                      ? 'Passwords do not match'
                      : null,
                ),
                const SizedBox(height: 10),
                Theme(
                  data: ThemeData(unselectedWidgetColor: Colors.white54),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: agreedToTerms,
                    onChanged: (val) => setState(() => agreedToTerms = val!),
                    title: const Text(
                      "I agree to Terms",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    activeColor: Colors.indigoAccent,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
                const SizedBox(height: 20),
                if (!signUpRequired)
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate() &&
                                agreedToTerms) {
                              setState(() => signUpRequired = true);
                              // UPDATED: Including phone number in MyUser
                              MyUser myUser = MyUser(
                                userId: '',
                                email: emailController.text.trim(),
                                name: nameController.text.trim(),
                                // Ensure your MyUser class/package supports this field
                                phoneNumber: phoneController.text.trim(),
                              );
                              context.read<AuthenticationBloc>().add(
                                SignUpRequired(
                                  myUser,
                                  passwordController.text.trim(),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigoAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Create Account",
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildGoogleButton(context),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Already using SpaceShare? ",
                            style: TextStyle(color: Colors.white70),
                          ),
                          GestureDetector(
                            onTap: widget.onSignInTap,
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                color: Colors.indigoAccent,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  const Center(
                    child: CircularProgressIndicator(
                      color: Colors.indigoAccent,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        onPressed: () {
          setState(() => signUpRequired = true);
          context.read<AuthenticationBloc>().add(const GoogleSignInRequired());
        },
        icon: const Icon(Icons.g_mobiledata, color: Colors.white, size: 30),
        label: const Text(
          "Continue with Google",
          style: TextStyle(color: Colors.white),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.indigoAccent, width: 2),
      ),
    );
  }
}
