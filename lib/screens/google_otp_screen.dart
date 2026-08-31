import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'dart:async';

class GoogleOtpScreen extends StatefulWidget {
  const GoogleOtpScreen({super.key});

  @override
  State<GoogleOtpScreen> createState() => _GoogleOtpScreenState();
}

class _GoogleOtpScreenState extends State<GoogleOtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool _isLoading = false;
  int _timerSeconds = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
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

  void _verifyOtp() async {
    String otp = _otpControllers.map((e) => e.text).join();
    if (otp == "123456") {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        Provider.of<UserProvider>(context, listen: false).setSessionVerified(true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP. Use 123456")),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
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
    final bool isSmallScreen = size.width < 380;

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
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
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
                  "Verification Required",
                  style: TextStyle(color: const Color(0xFF0F172A), fontSize: isSmallScreen ? 20 : 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "To secure your account, please enter your OTP",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: isSmallScreen ? 13 : 14, height: 1.5),
                ),
                const SizedBox(height: 48),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) => _buildOtpBox(index, size)),
                ),
                
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text("Didn't get the code? ", style: TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.w500)),
                        GestureDetector(
                          onTap: _timerSeconds == 0 ? _startTimer : null,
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
                const SizedBox(height: 40),
              ],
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

  Widget _buildOtpBox(int index, Size size) {
    bool hasFocus = _focusNodes[index].hasFocus;
    double boxWidth = (size.width - 48 - (5 * 8)) / 6;
    
    return Container(
      width: boxWidth.clamp(38, 48),
      height: 56,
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
