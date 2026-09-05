import 'dart:io';
import 'package:ailocity/screens/login_option_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user_profile.dart';
import '../providers/user_provider.dart';
import 'profile_setup_screen.dart';
import '../admin/admin_dashboard.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final dbService = Provider.of<DatabaseService>(context);
    final fbUser = authService.currentUser;

    return StreamBuilder<UserProfile?>(
      stream: fbUser != null ? dbService.streamUserProfile(fbUser.uid) : Stream.empty(),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black.withOpacity(0.1)),
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF0F172A), size: 14),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Profile",
              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18,fontFamily: 'Manrope'),
            ),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Exact Figma Header Section
                _buildHeaderSection(context, profile, fbUser?.photoURL),
                
                const SizedBox(height: 16),
                // KYC Banner
                _buildKycBanner(),
                
                const SizedBox(height: 24),
                // Details List
                _buildDetailsList(context, profile),
                
                const SizedBox(height: 24),
                // Logout Button
                _buildLogoutButton(context, authService),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderSection(BuildContext context, UserProfile? profile, String? googlePhoto) {
    ImageProvider? imageProvider;
    if (profile?.photoUrl != null && profile?.photoUrl != "skipped" && profile!.photoUrl!.isNotEmpty) {
      imageProvider = FileImage(File(profile.photoUrl!));
    } else if (googlePhoto != null && googlePhoto.isNotEmpty) {
      imageProvider = NetworkImage(googlePhoto);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 16,left: 4, right: 4), // Outer container padding
      child: Stack(
        children: [
          // Inner Frame (Exact 74px height and 16px radius as per Figma)
          Container(
            height: 84, // Slightly more than 74 to fit avatar well
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00A900).withOpacity(0.08), // Light Green
                  const Color(0xFFF9FBE7).withOpacity(0.5),   // Pale Yellow
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black.withOpacity(0.03)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  // Avatar with Orange Border
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFF6A00), width: 2.5),
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: imageProvider,
                      child: imageProvider == null ? const Icon(Icons.person, size: 30, color: Color(0xFFCBD5E1)) : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.name ?? "Ravi Gupta",
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Field Auditor & Agent",
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Edit Button solid orange (Positioned as per screenshot)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfileSetupScreen(isEditing: true)));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6A00),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit, color: Colors.white, size: 12),
                    SizedBox(width: 6),
                    Text("Edit", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKycBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.4), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            child: const Icon(Icons.verified, color: Colors.green, size: 22),
          ),
          const SizedBox(width: 8),
          const Text(
            "KYC Verified Profile",
            style: TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList(BuildContext context, UserProfile? profile) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          _buildInfoItem(Icons.email_outlined, "Email", profile?.email ?? "abc.efg@gmail.com", const Color(0xFFFFF7ED), const Color(0xFFFF6A00)),
          _buildDivider(),
          _buildInfoItem(Icons.phone_outlined, "Mobile", profile?.phone ?? "Not provided", const Color(0xFFFFF7ED), const Color(0xFFFF6A00)),
          _buildDivider(),
          _buildInfoItem(Icons.school_outlined, "Education", profile?.education ?? "Not provided", const Color(0xFFFFF7ED),const Color(0xFFFF6A00)),
          _buildDivider(),
          _buildInfoItem(Icons.work_outline, "Experience", profile?.experience ?? "Not provided", const Color(0xFFFFF7ED), const Color(0xFFFF6A00)),
          _buildDivider(),
          _buildSwitchItem(Icons.gps_fixed_outlined, "Auto GPS Capture", "Enabled", const Color(0xFFFFF7ED), const Color(0xFFFF6A00)),
          _buildDivider(),
          _buildAdminLink(context),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, Color bg, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchItem(IconData icon, String label, String value, Color bg, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Switch(
            value: true,
            activeColor: const Color(0xFF22C55E),
            onChanged: (v) {},
          ),
        ],
      ),
    );
  }

  Widget _buildAdminLink(BuildContext context) {
    return ListTile(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (c) => const AdminDashboard()));
      },
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), shape: BoxShape.circle),
        child: const Icon(Icons.admin_panel_settings_outlined, color: Colors.blue, size: 20),
      ),
      title: const Text("Admin Panel", style: TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: const Text("Manage system data", style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black26),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10),
      child: Divider(color: Colors.grey.shade100, height: 1),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthService authService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton(
        onPressed: () => _showLogoutConfirmationDialog(context, authService),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(double.infinity, 52),
          backgroundColor: const Color(0xFFFEF2F2),
          foregroundColor: const Color(0xFFEF4444),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 20),
            SizedBox(width: 8),
            Text("LogOut", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final userProvider = Provider.of<UserProvider>(context, listen: false);
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginOptionScreen()), (route) => false);
              await userProvider.signOut();
              await authService.signOut();
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
