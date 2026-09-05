import 'package:flutter/material.dart';
import '../widgets/dotted_divider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String selectedCategory = "All";
  final List<String> categories = ["All", "Tasks", "Training", "Earnings", "Campaign"];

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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
            ),
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF0F172A), size: 14),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18,fontFamily: 'Manrope'),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6A00),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(Icons.tune, color: Colors.white, size: 18),
              ),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          // 1. Categories
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: categories.map((cat) => _buildCategoryChip(cat)).toList(),
              ),
            ),
          ),
          const DottedDivider(),
          
          // 2. Notifications List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              children: [
                _buildDateHeader("Today", showMarkRead: true),
                const SizedBox(height: 16),
                _buildNotificationCard(
                  title: "Task Approved!",
                  description: "Your store visit task at Fresh Mart has been approved. You earned 50 credits.",
                  time: "2h ago",
                  icon: Icons.verified_user_rounded,
                  iconColor: const Color(0xFF008744),
                  bgColor: const Color(0xFFF0FDF4),
                  borderColor: const Color(0xFF22C55E).withValues(alpha: 0.2),
                  highlightText: "50 credits",
                ),
                const SizedBox(height: 16),

                _buildNotificationCard(
                  title: "Credits Added",
                  description: "You've earned 50 credits for completing a campaign task.",
                  time: "1h ago",
                  icon: Icons.stars_rounded,
                  iconColor: const Color(0xFFFF9F0A),
                  bgColor: const Color(0xFFFFF7ED),
                  borderColor: const Color(0xFFFF9F0A).withValues(alpha: 0.2),
                ),
                
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFDDDDDD),thickness: 1,),
                const SizedBox(height: 12),
                _buildDateHeader("Yesterday"),
                const SizedBox(height: 16),
                _buildNotificationCard(
                  title: "Task Rejected!",
                  description: "Your product demo task was rejected. Reason: Image is unclear.",
                  time: "24h ago",
                  icon: Icons.cancel_rounded,
                  iconColor: const Color(0xFFEF4444),
                  bgColor: const Color(0xFFFEF2F2),
                  borderColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
                ),

                const SizedBox(height: 12),
                const Divider(color: Color(0xFFDDDDDD),thickness: 1,),
                const SizedBox(height: 12),
                _buildDateHeader("Last 7 days"),
                const SizedBox(height: 16),
                _buildNotificationCard(
                  title: "New Campaign Available",
                  description: "A new campaign \"Yovi AI - Store Demo\" is now live. Check out and start earning!",
                  time: "2day ago",
                  icon: Icons.campaign_rounded,
                  iconColor: const Color(0xFF3B82F6),
                  bgColor: const Color(0xFFEFF6FF),
                  borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    bool isSelected = selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6A00) : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontWeight: isSelected ? FontWeight.bold: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Manrope',
          ),
        ),
      ),
    );
  }

  Widget _buildDateHeader(String title, {bool showMarkRead = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        if (showMarkRead)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: const Color(0xFFFF6A00).withValues(alpha: 0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check, color: Color(0xFFFF6A00), size: 14),
                    SizedBox(width: 4),
                    Text("Mark all read", style: TextStyle(color: Color(0xFFFF6A00), fontSize: 12, fontWeight: FontWeight.bold,fontFamily: 'Manrope')),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNotificationCard({
    required String title,
    required String description,
    required String time,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    String? highlightText,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title, 
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text(time, style: const TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
                    children: [
                      TextSpan(text: description.split(highlightText ?? "").first),
                      if (highlightText != null)
                        TextSpan(text: highlightText, style: const TextStyle(color: Color(0xFF008744), fontWeight: FontWeight.bold)),
                      if (highlightText != null)
                        TextSpan(text: description.split(highlightText).last),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
