import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../models/enums.dart';
import '../models/submission.dart';

class SubmitTaskScreen extends StatefulWidget {
  final String taskId;
  final String campaignId;
  final String campaignTitle;
  final double credits;

  const SubmitTaskScreen({
    super.key,
    required this.taskId,
    required this.campaignId,
    required this.campaignTitle,
    required this.credits,
  });

  @override
  State<SubmitTaskScreen> createState() => _SubmitTaskScreenState();
}

class _SubmitTaskScreenState extends State<SubmitTaskScreen> {
  final _feedbackController = TextEditingController();
  String _selectedInterest = "Interested";
  XFile? _capturedImage;
  bool _isLoading = false;

  final List<Map<String, String>> _interestLevels = [
    {"label": "Very Interested", "emoji": "😃"},
    {"label": "Not Interested", "emoji": "😡"},
    {"label": "Interested", "emoji": "🙂"},
    {"label": "Neutral", "emoji": "😐"},
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (image != null) {
      setState(() => _capturedImage = image);
    }
  }

  Future<void> _submitAudit() async {
    if (_capturedImage == null || _feedbackController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload photo and provide feedback!'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      // 1. Check Location Services & Permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw "Location services are disabled. Please enable GPS in your device settings.";
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw "Location permission is required to submit this task. Please grant permission.";
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Permission Required"),
              content: const Text("Location permissions are permanently denied. Please enable them in app settings to submit the task."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                TextButton(onPressed: () {
                  Navigator.pop(context);
                  Geolocator.openAppSettings();
                }, child: const Text("Open Settings")),
              ],
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // 2. Get Location
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );

      // 3. Upload Image
      final imageUrl = await apiService.uploadToCloudinary(File(_capturedImage!.path));
      if (imageUrl == null) throw "Image upload failed";

      // Create Submission
      final submission = Submission(
        id: "",
        agentId: userProvider.user?.id ?? "unknown",
        agentName: userProvider.user?.name ?? "Field Agent",
        shopName: "Task Execution", // Default or could be dynamic
        campaignId: widget.campaignId,
        taskId: widget.taskId,
        credits: widget.credits,
        selfieUrl: imageUrl,
        latitude: position.latitude,
        longitude: position.longitude,
        status: "pending",
        objections: _feedbackController.text.trim(),
        timestamp: DateTime.now(),
      );

      await dbService.submitAudit(submission);
      await taskProvider.updateTaskStatus(
        widget.taskId, 
        TaskStatus.submitted,
        selfieUrl: imageUrl,
        latitude: position.latitude,
        longitude: position.longitude,
        intent: _selectedInterest,
        objection: _feedbackController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task Submitted for Review!'), backgroundColor: Colors.green));
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0F172A).withValues(alpha: 0.1))),
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF0F172A), size: 14),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Task Submission", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18,fontFamily: 'Manrope')),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Upload Photo Section
                _buildSectionContainer(
                  title: "Upload Photo",
                  isRequired: true,
                  subtitle: "Add a clear photo of your visit",
                  icon: Icons.image_outlined,
                  iconColor: Colors.orange,
                  borderColor: const Color(0xFFFF9F0A).withValues(alpha: 0.2),
                  child: GestureDetector(
                    onTap: _takePhoto,
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
                      ),
                      child: _capturedImage != null 
                        ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(_capturedImage!.path), fit: BoxFit.cover))
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.black.withValues(alpha: 0.05))),
                                child: Icon(Icons.image_outlined, size: 32, color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 12),
                              const Text("Tap to upload photo", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                              Text("JPG, PNG (max 25 MB)", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                            ],
                          ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),

                // 2. Interest Level Section
                _buildSectionContainer(
                  title: "Interest Level",
                  isRequired: true,
                  subtitle: "How interested was the shop owner in the product?",
                  icon: Icons.emoji_emotions_outlined,
                  iconColor: const Color(0xFFEC4899),
                  borderColor: const Color(0xFFEC4899).withValues(alpha: 0.1),
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.5,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _interestLevels.map((interest) {
                      bool isSelected = _selectedInterest == interest['label'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedInterest = interest['label']!),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? const Color(0xFFFF9F0A) : Colors.grey.shade200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(interest['emoji']!, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(interest['label']!, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: const Color(0xFF0F172A))),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // 3. Client Feedback Section
                _buildSectionContainer(
                  title: "Client Feedback",
                  isRequired: true,
                  icon: Icons.chat_bubble_outline_rounded,
                  iconColor: const Color(0xFF0D9488),
                  borderColor: Colors.grey.shade100,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.withValues(alpha: 0.8)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: TextField(
                      controller: _feedbackController,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                      decoration: const InputDecoration(
                        hintText: "Enter owner feedback here...",
                        hintStyle: TextStyle(color: Colors.black26, fontSize: 13),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 4. Location Auto-capture Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.location_on_outlined, color: Color(0xFF3B82F6), size: 20),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          "Location will be automatically captured with this task.",
                          style: TextStyle(color: Color(0xFF3B82F6), fontSize: 13, fontWeight: FontWeight.w500,fontFamily: 'Manrope'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Submit Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitAudit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6A00),
                    minimumSize: const Size(double.infinity, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("Submit", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600,fontFamily: 'Manrope')),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    bool isRequired = false,
    String? subtitle,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              if (isRequired) const Text(" *", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
