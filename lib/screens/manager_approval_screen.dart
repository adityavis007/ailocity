import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';
import '../models/task_model.dart';
import '../models/enums.dart';

class ManagerApprovalScreen extends StatelessWidget {
  const ManagerApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final submittedTasks = taskProvider.tasks.where((t) => t.status == TaskStatus.submitted).toList();
    final approvedToday = taskProvider.tasks.where((t) => t.status == TaskStatus.approved).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Team Review", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Team Overview Header
          _buildTeamOverview(submittedTasks.length, approvedToday),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.pending_actions, color: Color(0xFFF97316), size: 22),
                SizedBox(width: 8),
                Text(
                  "Pending Verifications",
                  style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // 2. Submitted Visits List
          Expanded(
            child: submittedTasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    physics: const BouncingScrollPhysics(),
                    itemCount: submittedTasks.length,
                    itemBuilder: (context, index) {
                      return _buildApprovalCard(context, submittedTasks[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamOverview(int pending, int approved) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildOverviewStat(pending.toString(), "Pending", const Color(0xFFF97316)),
          _buildVerticalDivider(),
          _buildOverviewStat(approved.toString(), "Verified", const Color(0xFF22C55E)),
          _buildVerticalDivider(),
          _buildOverviewStat("12", "Team", const Color(0xFF6366F1)),
        ],
      ),
    );
  }

  Widget _buildOverviewStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.black38, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 30, width: 1, color: Colors.grey.shade100);
  }

  Widget _buildApprovalCard(BuildContext context, TaskModel task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFFFF7ED),
                child: Icon(Icons.person, size: 20, color: Color(0xFFF97316)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Field Agent", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15)),
                    Text("Today, 02:45 PM", style: TextStyle(color: Colors.black38, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.image_outlined, color: Color(0xFFF97316), size: 20),
              )
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(height: 1, color: Color(0xFFF8F9FA)),
          ),
          Text(task.title, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildFeedbackBadge(task.customerIntent ?? "Interested"),
              const SizedBox(width: 8),
              Text("Obj: ${task.objections ?? 'None'}", style: const TextStyle(color: Colors.black45, fontSize: 13)),
            ],
          ),
          if (task.latitude != null && task.longitude != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, color: Color(0xFF166534), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    "GPS: ${task.latitude!.toStringAsFixed(4)}, ${task.longitude!.toStringAsFixed(4)}",
                    style: const TextStyle(color: Color(0xFF166534), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showRejectDialog(context, task),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text("Reject", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _approveTask(context, task),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(0, 48),
                    elevation: 0,
                  ),
                  child: const Text("Approve", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFeedbackBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(color: Color(0xFFF97316), fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  void _approveTask(BuildContext context, TaskModel task) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    taskProvider.updateTaskStatus(task.id, TaskStatus.approved);
    userProvider.updateWalletAfterApproval(task.payoutAmount);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Visit Approved! ₹${task.payoutAmount} credited to agent."),
        backgroundColor: const Color(0xFF22C55E),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, TaskModel task) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Reject Visit", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        content: TextField(
          controller: reasonController,
          style: const TextStyle(color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            hintText: "Enter rejection reason...",
            hintStyle: const TextStyle(color: Colors.black26),
            filled: true,
            fillColor: const Color(0xFFF8F9FA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.black38))),
          TextButton(
            onPressed: () {
              Provider.of<TaskProvider>(context, listen: false).updateTaskStatus(task.id, TaskStatus.rejected);
              Navigator.pop(context);
            },
            child: const Text("Confirm Rejection", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_user_outlined, size: 64, color: Colors.black12),
          const SizedBox(height: 16),
          const Text("All caught up!", style: TextStyle(color: Colors.black38, fontWeight: FontWeight.bold)),
          const Text("No pending reviews for today.", style: TextStyle(color: Colors.black26, fontSize: 13)),
        ],
      ),
    );
  }
}
