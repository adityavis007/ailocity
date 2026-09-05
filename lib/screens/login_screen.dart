import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController(text: "123456");
  String? _verificationId;
  bool _isLoading = false;
  bool _showPhoneFields = false;

  void _loginWithGoogle(BuildContext context) async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = await authService.signInWithGoogle();
    setState(() => _isLoading = false);
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Google Sign In Failed.")),
        );
      }
    }
  }

  void _sendAndVerifyOtp() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter phone number")));
      return;
    }
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);

    await authService.signInWithPhone(
      phoneNumber: _phoneController.text,
      onCodeSent: (verId) async {
        _verificationId = verId;
        final user = await authService.verifyOtp(verId, _otpController.text);
        if (mounted) setState(() => _isLoading = false);
      },
      onFailed: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  // App Logo
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 120,
                      width: 120,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.rocket_launch,
                          size: 60,
                          color: Color(0xFFF97316),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    "Welcome Back",
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Log in to continue your journey with Ailocity",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black38, fontSize: 16),
                  ),
                  const SizedBox(height: 60),

                  if (!_showPhoneFields) ...[
                    // Google Button
                    _buildActionButton(
                      onPressed: () => _loginWithGoogle(context),
                      icon: Icons.g_mobiledata, // Should ideally be Google Logo Image
                      label: "Continue with Google",
                      color: Colors.white,
                      textColor: const Color(0xFF0F172A),
                      hasBorder: true,
                    ),
                    const SizedBox(height: 16),
                    // Phone Button
                    _buildActionButton(
                      onPressed: () => setState(() => _showPhoneFields = true),
                      icon: Icons.phone_android_outlined,
                      label: "Continue with Phone",
                      color: const Color(0xFFF97316),
                      textColor: Colors.white,
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ", style: TextStyle(color: Colors.black38)),
                        Text("Sign Up", style: TextStyle(color: Color(0xFFF97316), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ] else ...[
                    // Phone Fields
                    _buildTextField("Phone Number", Icons.phone_outlined, _phoneController),
                    const SizedBox(height: 16),
                    _buildTextField("OTP (123456 for test)", Icons.lock_outline, _otpController, isOtp: true),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _sendAndVerifyOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text(
                        "Verify & Login",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _showPhoneFields = false),
                      child: const Text("Use Social Login", style: TextStyle(color: Colors.black38)),
                    ),
                  ],

                  const SizedBox(height: 60),
                  const Center(
                    child: Text(
                      "By logging in, you agree to our Terms and Privacy Policy",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black26, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Color(0xFFF97316))),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    bool hasBorder = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          side: hasBorder ? BorderSide(color: Colors.grey.shade200) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: textColor, fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller, {bool isOtp = false}) {
    return TextField(
      controller: controller,
      keyboardType: isOtp ? TextInputType.number : TextInputType.phone,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black12, fontSize: 15),
        prefixIcon: Icon(icon, color: Colors.black26),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFF97316), width: 1),
        ),
      ),
    );
  }
}
