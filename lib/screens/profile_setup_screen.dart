import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  final bool isEditing;
  const ProfileSetupScreen({super.key, this.isEditing = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _name, _dob, _place, _pincode, _education, _experience;
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isEditing && !_isInitialized) {
      _loadExistingData();
      _isInitialized = true;
    }
  }

  void _loadExistingData() async {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    if (user != null) {
      final profile = await dbService.getUserProfile(user.uid);
      if (profile != null) {
        setState(() {
          _name = profile.name;
          _dob = profile.dob;
          _place = profile.place;
          _pincode = profile.pincode;
          _education = profile.education;
          _experience = profile.experience;
        });
      }
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final user = authService.currentUser;

      if (user != null) {
        final profile = UserProfile(
          uid: user.uid,
          name: _name,
          email: user.email,
          phone: user.phoneNumber,
          dob: _dob,
          place: _place,
          pincode: _pincode,
          education: _education,
          experience: _experience,
          isKycVerified: true,
        );
        await dbService.saveUserProfile(profile);
        
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          // If photo is already present, mark as complete. 
          // AuthWrapper will handle the fine-grained redirection if photo is missing.
          if (profile.photoUrl != null && profile.photoUrl!.isNotEmpty) {
            await userProvider.setProfileComplete(true);
          }
          
          if (widget.isEditing) {
            Navigator.pop(context);
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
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
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFF97316)))
        : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Text(
                          "Setup Your Profile",
                          style: TextStyle(color: const Color(0xFF0F172A), fontSize: isSmallScreen ? 22 : 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Tell us about yourself!",
                          style: TextStyle(color: Colors.black45, fontSize: isSmallScreen ? 13 : 15),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  _buildLabel("Your Name"),
                  _buildField("e.g. Ravi Gupta", (v) => _name = v, initialValue: _name),
                  
                  _buildLabel("Date Of birth"),
                  _buildField("DD - MM - YYYY", (v) => _dob = v, initialValue: _dob),
                  
                  _buildLabel("Place"),
                  _buildField("e.g. Lucknow", (v) => _place = v, initialValue: _place),
                  
                  _buildLabel("Pin Code"),
                  _buildField("e.g. 226001", (v) => _pincode = v, keyboardType: TextInputType.number, initialValue: _pincode),
                  
                  _buildLabel("Education"),
                  _buildField("e.g. Graduate", (v) => _education = v, initialValue: _education),
                  
                  _buildLabel("Experience"),
                  _buildField("e.g. 1 Year Field Work", (v) => _experience = v, initialValue: _experience),
                  
                  const SizedBox(height: 50),
                  ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52), // Refined height
                    ),
                    child: const Text("Continue"),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildField(String hint, Function(String?) onSaved, {TextInputType? keyboardType, String? initialValue}) {
    return TextFormField(
      initialValue: initialValue,
      key: Key("${hint}_${initialValue ?? ""}"),
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26, fontSize: 13, fontWeight: FontWeight.normal),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15), // Refined padding
      ),
      keyboardType: keyboardType,
      onSaved: onSaved,
      validator: (v) => v == null || v.isEmpty ? "Required" : null,
    );
  }
}
