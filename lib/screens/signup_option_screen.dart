import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'mobile_auth_screen.dart';

class SignupOptionScreen extends StatefulWidget {
  const SignupOptionScreen({super.key});

  @override
  State<SignupOptionScreen> createState() => _SignupOptionScreenState();
}

class _SignupOptionScreenState extends State<SignupOptionScreen> {
  bool _isLoading = false;

  void _loginWithGoogle(BuildContext context) async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    try {
      // Explicitly set verification to false for fresh signup
      await userProvider.setSessionVerified(false);
      
      final userCredential = await authService.signInWithGoogle();
      
      if (userCredential != null && userCredential.user != null) {
        final idToken = await authService.getIdToken();
        if (idToken != null) {
          await apiService.googleLogin(
            idToken: idToken,
            email: userCredential.user!.email ?? "",
            name: userCredential.user!.displayName ?? "User Name",
            photoUrl: userCredential.user!.photoURL,
          );
        }
      } else {
        // Reset verification if cancelled
        await userProvider.setSessionVerified(true);
      }
    } catch (e) {
      debugPrint("Signup Error: $e");
      if (mounted) {
        await userProvider.setSessionVerified(true);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Signup Failed: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black.withOpacity(0.05)),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 14, color: Colors.black87),
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 120,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.rocket_launch,
                        size: 60,
                        color: Color(0xFFFF6A00),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 48),
                const Text(
                  "Join Ailocity",
                  style: TextStyle(color: Color(0xFF0F172A), fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Create an account to start your journey\nwith Ailocity",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black38, fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 60),
                
                // Google Button
                _buildActionButton(
                  onPressed: () => _loginWithGoogle(context),
                  icon: Icons.g_mobiledata,
                  label: "Sign up with Google",
                  color: Colors.white,
                  textColor: const Color(0xFF0F172A),
                  hasBorder: true,
                ),
                const SizedBox(height: 16),
                
                // Phone Button
                _buildActionButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (c) => const MobileAuthScreen()));
                  },
                  icon: Icons.phone_android_outlined,
                  label: "Sign up with Phone",
                  color: const Color(0xFFFF6A00),
                  textColor: Colors.white,
                ),
                
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? ", style: TextStyle(color: Colors.black38, fontSize: 15)),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text("Log In", style: TextStyle(color: Color(0xFFFF6A00), fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ],
                ),
                
                const SizedBox(height: 80),
                const Text(
                  "By signing up, you agree to our Terms and Privacy Policy",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black26, fontSize: 13),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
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
      height: 52, // Refined height
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          side: hasBorder ? BorderSide(color: Colors.grey.shade200) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor == Colors.white ? Colors.white : Colors.blue, size: 24),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
