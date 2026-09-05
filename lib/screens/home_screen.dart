import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/enums.dart';
import '../services/auth_service.dart';
import 'profile_screen.dart';
import 'training_screen.dart';

import 'notifications_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = userProvider.user;
    final fbUser = authService.currentUser;
    final isManager = user?.role == UserRole.manager;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Profile Icon
              _buildHeader(context, user?.name ?? "User", user?.role.name.toUpperCase() ?? "AGENT", user?.walletBalance ?? 0.0, user?.photoUrl, fbUser?.photoURL),
              
              const SizedBox(height: 24),
              
              // Banner
              if (!isManager) _buildTrainingAlert(context, size),
              
              const SizedBox(height: 24),
              
              // Stats
              _buildStatsRow(isManager),
              
              const SizedBox(height: 16),
              
              Text(
                "Recent Activity",
                style: TextStyle(color: const Color(0xFF0F172A), fontSize: size.width * 0.045, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              _buildActivityPlaceholder(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name, String role, double balance, String? localPhoto, String? googlePhoto) {
    ImageProvider? imageProvider;
    if (localPhoto != null && localPhoto != "skipped" && localPhoto.isNotEmpty) {
      imageProvider = FileImage(File(localPhoto));
    } else if (googlePhoto != null && googlePhoto.isNotEmpty) {
      imageProvider = NetworkImage(googlePhoto);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFF97316), width: 1.5),
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFEEEBFF),
                    backgroundImage: imageProvider,
                    child: imageProvider == null 
                      ? const Icon(Icons.person, color: Color(0xFF6366F1), size: 24)
                      : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Hello, $name",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        role,
                        style: const TextStyle(color: Color(0xFFF97316), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
          },
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
              ],
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: Color(0xFF0F172A), size: 24),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrainingAlert(BuildContext context, Size size) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFFB923C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: const Color(0xFFF97316).withOpacity(0.25), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Text("Level Up Your Skills", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "Complete pending training modules to start earning high-value tasks.",
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const TrainingScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFF97316),
              minimumSize: const Size(140, 40),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            child: const Text("Go to Training"),
          )
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isManager) {
    return Row(
      children: [
        _buildStatCard(isManager ? "Team" : "Tasks", isManager ? "12" : "05", Icons.assignment_outlined, const Color(0xFFF97316)),
        const SizedBox(width: 12),
        _buildStatCard(isManager ? "Approvals" : "Visits", isManager ? "08" : "124", Icons.verified_outlined, const Color(0xFF22C55E)),
        const SizedBox(width: 12),
        _buildStatCard("Earnings", "₹1,240", Icons.account_balance_wallet_outlined, const Color(0xFF6366F1)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
          border: Border.all(color: Colors.grey.shade50),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: color.withOpacity(0.08), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontSize: 10, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: const Column(
        children: [
          Icon(Icons.history_toggle_off, color: Colors.black12, size: 40),
          SizedBox(height: 16),
          Text("No recent activity", style: TextStyle(color: Colors.black26, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
