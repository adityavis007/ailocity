import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'mobile_auth_screen.dart';
import 'signup_option_screen.dart';

class LoginOptionScreen extends StatefulWidget {
  const LoginOptionScreen({super.key});

  @override
  State<LoginOptionScreen> createState() => _LoginOptionScreenState();
}

class _LoginOptionScreenState extends State<LoginOptionScreen> {
  bool _isLoading = false;

  void _loginWithGoogle(BuildContext context) async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // Explicitly set verification to false for fresh login
    userProvider.setSessionVerified(false);
    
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
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35.0, vertical: 30.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Rocket Logo
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 150,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Welcome to",
                    style: TextStyle(
                      color: Color(0xFF1E293B), 
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Text(
                    "Ailocity",
                    style: TextStyle(
                      color: Color(0xFFFF6A00),
                      fontSize: 45,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Continue with Google Button
                  _buildGoogleButton(),
                  
                  const SizedBox(height: 20),
                  // Or Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade200, thickness: 1)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text("Or", style: TextStyle(color: Colors.black38, fontSize: 16)),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade200, thickness: 1)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Log In Button
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (c) => const MobileAuthScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6A00),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("Log In", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  
                  // Sign Up Button
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (c) => const SignupOptionScreen()));
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFF6A00), width: 1.5),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      foregroundColor: const Color(0xFFFF6A00),
                    ),
                    child: const Text("Sign Up", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  
                  const SizedBox(height: 80),
                  // Terms text
                  Column(
                    children: [
                      const Text(
                        "By continuing, you agree to our",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black45, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Terms of Service", style: TextStyle(color: const Color(0xFFFF6A00).withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.bold)),
                          const Text(" and ", style: TextStyle(color: Colors.black45, fontSize: 14, fontWeight: FontWeight.w500)),
                          Text("Privacy Policy", style: TextStyle(color: const Color(0xFFFF6A00).withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.white70,
              child: const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
            ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => _loginWithGoogle(context),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.g_mobiledata, color: Colors.blue, size: 32),
            const SizedBox(width: 12),
            const Text(
              "Continue with google",
              style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
