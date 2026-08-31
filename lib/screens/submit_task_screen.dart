import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../models/enums.dart';

class SubmitTaskScreen extends StatefulWidget {
  final String taskId;
  final String campaignId;
  final String campaignTitle;

  const SubmitTaskScreen({
    super.key,
    required this.taskId,
    required this.campaignId,
    required this.campaignTitle,
  });

  @override
  State<SubmitTaskScreen> createState() => _SubmitTaskScreenState();
}

class _SubmitTaskScreenState extends State<SubmitTaskScreen> {
  final _shopNameController = TextEditingController();
  final _objectionController = TextEditingController();
  
  XFile? _capturedImage;
  Position? _currentPosition;
  bool _isLoading = false;
  bool _isLocationLoading = false;

  // 1. Photo capture function
  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (image != null) {
      setState(() => _capturedImage = image);
    }
  }

  // 2. GPS Location fetch function
  Future<void> _getLocation() async {
    setState(() => _isLocationLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Location Services Disabled"),
              content: const Text("Please enable location services in settings."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Geolocator.openLocationSettings();
                  }, 
                  child: const Text("Open Settings")
                ),
              ],
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        );
        setState(() => _currentPosition = position);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location Error: $e')));
    } finally {
      if (mounted) setState(() => _isLocationLoading = false);
    }
  }

  // 3. Submit data to Backend & Provider
  Future<void> _submitAudit() async {
    if (_shopNameController.text.isEmpty || _capturedImage == null || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields, take photo, and fetch location!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);

      // Step A: Upload Image to Cloudinary
      final imageUrl = await apiService.uploadToCloudinary(File(_capturedImage!.path));
      
      if (imageUrl == null) {
        throw "Image upload failed. Check your internet connection.";
      }

      // Step B: Submit to Backend
      final success = await apiService.submitAudit(
        shopName: _shopNameController.text.trim(),
        feedback: _objectionController.text.trim(),
        lat: _currentPosition!.latitude,
        lng: _currentPosition!.longitude,
        selfieUrl: imageUrl,
        campaignId: widget.campaignId,
      );

      if (success) {
        // Step C: Update local Provider state immediately
        taskProvider.updateTaskStatus(
          widget.taskId, 
          TaskStatus.submitted,
          selfieUrl: imageUrl,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Audit Submitted Successfully!'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      } else {
        throw "Backend submission failed.";
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.campaignTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Uploading Audit Details...", style: TextStyle(color: Color(0xFF0F172A))),
            ],
          ))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionLabel("Shop Details"),
                _buildTextField(_shopNameController, "Shop Name", Icons.store_outlined),
                const SizedBox(height: 16),
                _buildTextField(_objectionController, "Client Feedback/Objection", Icons.feedback_outlined, maxLines: 3),
                
                const SizedBox(height: 32),
                _buildSectionLabel("Verification"),
                
                // Camera Section
                _buildActionButton(
                  onPressed: _takePhoto,
                  icon: Icons.camera_alt_outlined,
                  label: _capturedImage == null ? 'Take Shop Selfie' : 'Retake Selfie',
                  color: const Color(0xFF1E293B),
                  isCaptured: _capturedImage != null,
                ),
                
                const SizedBox(height: 16),
                
                // Location Section
                _buildActionButton(
                  onPressed: _getLocation,
                  icon: Icons.location_on_outlined,
                  label: _currentPosition == null ? 'Fetch Current GPS' : 'GPS Captured',
                  color: const Color(0xFF1E293B),
                  isCaptured: _currentPosition != null,
                  isLoading: _isLocationLoading,
                ),

                const SizedBox(height: 48),

                ElevatedButton(
                  onPressed: _submitAudit,
                  style: theme.elevatedButtonTheme.style,
                  child: const Text('SUBMIT AUDIT'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26),
        prefixIcon: Icon(icon, color: Colors.black26),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
    bool isCaptured = false,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      height: 70,
      decoration: BoxDecoration(
        color: isCaptured ? const Color(0xFFFFF7ED) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCaptured ? const Color(0xFFF97316) : Colors.grey.shade100, 
          width: 1
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(icon, color: isCaptured ? const Color(0xFFF97316) : Colors.black26),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isCaptured ? const Color(0xFFF97316) : const Color(0xFF0F172A),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF97316)))
              else if (isCaptured)
                const Icon(Icons.check_circle, color: Color(0xFFF97316)),
            ],
          ),
        ),
      ),
    );
  }
}
