import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';
import '../providers/user_provider.dart';

class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  File? _image;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveAndContinue({bool skip = false}) async {
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final user = authService.currentUser;

      if (user != null) {
        String finalPhotoUrl = "skipped";
        
        if (!skip && _image != null) {
          final bytes = await _image!.readAsBytes();
          final fileName = "profile_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg";
          finalPhotoUrl = await dbService.uploadFile("profile_photos", bytes, fileName);
        }

        final profile = await dbService.getUserProfile(user.uid);
        if (profile != null) {
          final updatedProfile = UserProfile(
            uid: profile.uid,
            name: profile.name,
            email: profile.email,
            phone: profile.phone,
            city: profile.city,
            pincode: profile.pincode,
            education: profile.education,
            experience: profile.experience,
            latitude: profile.latitude,
            longitude: profile.longitude,
            isKycVerified: profile.isKycVerified,
            dob: profile.dob,
            place: profile.place,
            photoUrl: finalPhotoUrl,
          );
          await dbService.saveUserProfile(updatedProfile);
          
          if (mounted) {
             final userProvider = Provider.of<UserProvider>(context, listen: false);
             await userProvider.setProfileComplete(true);
          }
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isSmallScreen = size.width < 380;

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
        actions: [
          TextButton(
            onPressed: () => _saveAndContinue(skip: true),
            child: Row(
              children: [
                Text("Skip", style: TextStyle(color: const Color(0xFFF97316), fontWeight: FontWeight.bold, fontSize: isSmallScreen ? 14 : 15)),
                const Icon(Icons.chevron_right, color: Color(0xFFF97316), size: 18),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFF97316)))
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text(
                  "One Last Thing",
                  style: TextStyle(color: const Color(0xFF0F172A), fontSize: isSmallScreen ? 22 : 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Add a photo to personalized your journey",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: isSmallScreen ? 14 : 15, height: 1.5),
                ),
                const SizedBox(height: 60),
                
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildBubble(0, 110),
                      _buildBubble(45, 130),
                      _buildBubble(90, 120),
                      _buildBubble(135, 140),
                      _buildBubble(180, 115),
                      _buildBubble(225, 135),
                      _buildBubble(270, 125),
                      _buildBubble(315, 145),
                      
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 180, // Refined from 210
                          height: 180,
                          decoration: const BoxDecoration(shape: BoxShape.circle),
                          child: CustomPaint(
                            painter: DashedCirclePainter(color: const Color(0xFFF97316).withOpacity(0.5)),
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: _image != null 
                                ? ClipOval(child: Image.file(_image!, fit: BoxFit.cover))
                                : Center(
                                    child: Icon(Icons.camera_alt_outlined, color: const Color(0xFFF97316), size: 44),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                ElevatedButton(
                  onPressed: _image != null ? () => _saveAndContinue(skip: false) : _pickImage,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52), // Refined height
                  ),
                  child: Text(_image != null ? "Continue" : "Upload Photo"),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
    );
  }

  Widget _buildBubble(double angle, double dist) {
    return Transform.translate(
      offset: Offset.fromDirection(angle * (3.14 / 180), dist),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: const Color(0xFFF97316).withOpacity(0.08),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class DashedCirclePainter extends CustomPainter {
  final Color color;
  DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 8, dashSpace = 8, startAngle = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    while (startAngle < 360) {
      canvas.drawArc(rect, startAngle * (3.14 / 180), dashWidth * (3.14 / 180), false, paint);
      startAngle += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
