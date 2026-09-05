import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user_profile.dart';
import 'main_screen.dart';
import 'dart:async';

class MobileAuthScreen extends StatefulWidget {
  final bool isGoogleFlow;
  final String? googleEmail;

  const MobileAuthScreen({super.key, this.isGoogleFlow = false, this.googleEmail});

  @override
  State<MobileAuthScreen> createState() => _MobileAuthScreenState();
}

class _MobileAuthScreenState extends State<MobileAuthScreen> {
  late int _step; 
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  
  String? _verificationId;
  bool _isLoading = false;
  String _otpMethod = "WhatsApp";
  int _timerSeconds = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // If it's google flow, start from OTP step
    _step = widget.isGoogleFlow ? 1 : 0;
    if (widget.isGoogleFlow) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timerSeconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        _timer?.cancel();
      }
    });
  }

  void _sendOtp() async {
    String phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter a valid 10-digit number")));
      return;
    }

    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      String fullPhone = "+91$phone";
      await authService.signInWithPhone(
        phoneNumber: fullPhone,
        onCodeSent: (verId) {
          setState(() {
            _verificationId = verId;
            _isLoading = false;
            _step = 1;
          });
          _startTimer();
        },
        onFailed: (error) {
          setState(() => _isLoading = false);
          // Special handling for Billing Error during development
          if (error.contains("BILLING_NOT_ENABLED") || error.contains("billing")) {
             debugPrint("Development Mode: Bypassing Billing Error");
             setState(() {
                _verificationId = "MOCK_VERIFICATION_ID";
                _step = 1;
             });
             _startTimer();
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text("SMS Service Disabled. Using Development Mode (OTP: 123456)"))
             );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
          }
        },
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _verifyOtp() async {
    String otp = _otpControllers.map((e) => e.text).join();
    if (otp.length < 6) return;

    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    try {
      if (widget.isGoogleFlow || _verificationId == "MOCK_VERIFICATION_ID") {
        // Special dummy logic for Google Flow or Mock Phone Flow
        if (otp == "123456") {
          final user = authService.currentUser;
          
          if (user != null) {
            // CRITICAL: Ensure profile exists in Firestore for persistence
            final profile = await dbService.getUserProfile(user.uid);
            if (profile == null) {
              await dbService.saveUserProfile(UserProfile(
                uid: user.uid,
                phone: widget.isGoogleFlow ? "Verified via Google" : "+91 ${_phoneController.text}",
                email: user.email,
                name: user.displayName,
                photoUrl: user.photoURL,
              ));
            }
          } else if (_verificationId == "MOCK_VERIFICATION_ID") {
            // If mock phone flow and no user, we need to sign in anonymously to get a UID
            final cred = await authService.signInAnonymously();
            if (cred != null && cred.user != null) {
              final profile = await dbService.getUserProfile(cred.user!.uid);
              if (profile == null) {
                await dbService.saveUserProfile(UserProfile(
                  uid: cred.user!.uid,
                  phone: "+91 ${_phoneController.text}",
                ));
              }
            }
          }

          await userProvider.setSessionVerified(true);
          if (mounted) {
            setState(() => _isLoading = false);
            // Navigation will be handled by AuthWrapper in main.dart 
            // because isSessionVerified changed.
          }
          return;
        } else {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid OTP. Use 123456")));
          return;
        }
      }

      // Normal Phone Auth logic (When billing is enabled later)
      if (_verificationId == null) return;
      final credential = await authService.verifyOtp(_verificationId!, otp);
      
      if (credential != null) {
        final user = authService.currentUser;
        if (user != null) {
          final profile = await dbService.getUserProfile(user.uid);
          if (profile == null) {
            await dbService.saveUserProfile(UserProfile(
              uid: user.uid,
              phone: "+91 ${_phoneController.text}",
              email: user.email,
            ));
          }
          
          if (mounted) {
            await userProvider.setSessionVerified(true);
            setState(() => _isLoading = false);
            Navigator.pushAndRemoveUntil(
              context, 
              MaterialPageRoute(builder: (c) => const MainScreen()), 
              (route) => false
            );
          }
        }
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid OTP")));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Verification Error: $e")));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFA),
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black.withOpacity(0.05)),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 14, color: Colors.black87),
            padding: EdgeInsets.zero,
            onPressed: () {
              if (_step == 1) {
                setState(() => _step = 0);
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ),
      ),
      body: Stack(
        children: [
          _step == 0 ? _buildPhoneInput(size) : _buildOtpInput(size),
          if (_isLoading)
            Container(
              color: Colors.white70,
              child: const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
            ),
        ],
      ),
    );
  }

  Widget _buildPhoneInput(Size size) {
    final bool isSmallScreen = size.width < 380;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 120, // Refined from 140
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFEEEBFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mobile_friendly_rounded, size: 50, color: Color(0xFF6366F1)),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "Enter Your Mobile Number",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF0F172A), 
              fontSize: isSmallScreen ? 20 : 24, 
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "We will send you a 6-digit OTP to\nverify your number",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black45, fontSize: isSmallScreen ? 13 : 14, height: 1.5),
          ),
          const SizedBox(height: 40),
          
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Your Phone Number", 
              style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          
          Row(
            children: [
              Container(
                height: 52, // Refined from 56
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFF6A00).withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flag_rounded, color: Colors.orange, size: 18),
                    const SizedBox(width: 8),
                    const Text("+91", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFF6A00)),
                  ),
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1, color: Color(0xFF0F172A)),
                    decoration: const InputDecoration(
                      hintText: "Enter number",
                      hintStyle: TextStyle(color: Colors.black12, fontSize: 14),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 13),
                      filled: false,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Receive OTP Via", 
              style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(height: 14),
          
          _buildMethodTile("WhatsApp", Icons.chat_bubble_outline, const Color(0xFF25D366)),
          const SizedBox(height: 12),
          _buildMethodTile("SMS", Icons.message_outlined, const Color(0xFF6366F1)),
          
          const SizedBox(height: 60),
          ElevatedButton(
            onPressed: _isLoading ? null : _sendOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6A00),
              minimumSize: const Size(double.infinity, 52), // Refined height
              elevation: 0,
            ),
            child: const Text("Continue", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMethodTile(String method, IconData icon, Color iconColor) {
    bool isSelected = _otpMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _otpMethod = method),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF6A00) : Colors.grey.shade100, 
            width: isSelected ? 1.2 : 1
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: iconColor.withOpacity(0.08), shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              method, 
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const Spacer(),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off, 
              color: isSelected ? const Color(0xFFFF6A00) : Colors.grey.shade200,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpInput(Size size) {
    final bool isSmallScreen = size.width < 380;
    final displayIdentity = widget.isGoogleFlow ? (widget.googleEmail ?? "your email") : "+91 **********";
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.isGoogleFlow) {
          Provider.of<AuthService>(context, listen: false).signOut();
        } else {
          setState(() => _step = 0);
        }
      },
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEBFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_person_rounded, size: 50, color: Color(0xFF6366F1)),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Enter OTP",
              style: TextStyle(color: const Color(0xFF0F172A), fontSize: isSmallScreen ? 20 : 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "We have send a 6-digit code to\n$displayIdentity",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black45, fontSize: isSmallScreen ? 13 : 14, height: 1.5),
            ),
            const SizedBox(height: 48),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) => _buildOtpBox(index, size)),
            ),
            
            const SizedBox(height: 32),
            if (!widget.isGoogleFlow) // Hide timer and resend for google dummy flow
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text("Didn't get the code? ", style: TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.w500)),
                      GestureDetector(
                        onTap: _timerSeconds == 0 ? _sendOtp : null,
                        child: Text(
                          "Resend it",
                          style: TextStyle(
                            color: _timerSeconds == 0 ? const Color(0xFFFF6A00) : Colors.black26,
                            fontWeight: FontWeight.bold,
                            fontSize: 13
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Color(0xFFFF6A00), shape: BoxShape.circle),
                        child: const Icon(Icons.access_time_filled, color: Colors.white, size: 10),
                      ),
                      const SizedBox(width: 6),
                      Text("${_timerSeconds}s", style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            
            const SizedBox(height: 80),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6A00),
                minimumSize: const Size(double.infinity, 52),
                elevation: 0,
              ),
              child: const Text("Verify", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (widget.isGoogleFlow)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: Text("Hint: Use 123456", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index, Size size) {
    bool hasFocus = _focusNodes[index].hasFocus;
    double boxWidth = (size.width - 48 - (5 * 8)) / 6;
    
    return Container(
      width: boxWidth.clamp(38, 48),
      height: 56, // Refined from 60
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasFocus ? const Color(0xFFFF6A00) : Colors.grey.shade200, 
          width: hasFocus ? 1.4 : 1
        ),
      ),
      child: Center(
        child: TextField(
          controller: _otpControllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          keyboardType: TextInputType.number,
          maxLength: 1,
          decoration: const InputDecoration(
            counterText: "", 
            border: InputBorder.none, 
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            filled: false,
          ),
          onChanged: (value) {
            setState(() {});
            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            if (value.isNotEmpty && index == 5) {
              FocusScope.of(context).unfocus();
            }
          },
        ),
      ),
    );
  }
}
