import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'submit_task_screen.dart';

class CompleteTaskSelectionScreen extends StatelessWidget {
  final TaskModel task;
  
  const CompleteTaskSelectionScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
          "Complete Task",
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 22, fontFamily: 'Manrope'),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSelectionTile(
              context,
              title: "Task Completed Successfully",
              icon: Icons.verified,
              iconColor: const Color(0xFF008744),
              bgColor: const Color(0xFFE8F5E9),
              borderColor: const Color(0xFFC8E6C9),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => SubmitTaskScreen(
                      taskId: task.id,
                      campaignId: task.campaignId ?? "",
                      campaignTitle: task.title,
                      credits: task.credits,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildSelectionTile(
              context,
              title: "Owner Not Available",
              icon: Icons.person_off,
              iconColor: const Color(0xFFF97316),
              bgColor: const Color(0xFFFFF3E0),
              borderColor: const Color(0xFFFFE0B2),
              onTap: () {
                // Handle owner not available logic or just pop for now
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon")));
              },
            ),
            const SizedBox(height: 16),
            _buildSelectionTile(
              context,
              title: "Other Issue",
              icon: Icons.more_horiz,
              iconColor: const Color(0xFF64748B),
              bgColor: const Color(0xFFF1F5F9),
              borderColor: const Color(0xFFE2E8F0),
              onTap: () {
                // Handle other issue logic
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon")));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFF0F172A), size: 14),
          ],
        ),
      ),
    );
  }
}
