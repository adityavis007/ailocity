import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../models/enums.dart';
import '../providers/task_provider.dart';
import '../services/auth_service.dart';
import '../widgets/dotted_divider.dart';
import 'complete_task_selection_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final TaskModel task;
  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final dateFormat = DateFormat('dd.MMM.yyyy - hh:mm a');

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final userId = auth.currentUser?.uid;
    
    final status = widget.task.status;
    
    final isSubmitted = status == TaskStatus.submitted;
    final isApproved = status == TaskStatus.approved;
    final isRejected = status == TaskStatus.rejected;
    final isCompleted = isSubmitted || isApproved || isRejected;
    
    // Check if task is accepted BY THE CURRENT USER
    final bool isAcceptedByMe = (status == TaskStatus.accepted || isCompleted) && widget.task.assignedAgentId == userId;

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
        title: const Text("Task Details", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Manrope')),
        centerTitle: false,
        actions: [
          if (isSubmitted) _buildStatusBadge("Under Review", const Color(0xFFF5F3FF), const Color(0xFF8B5CF6), Icons.manage_search_rounded),
          if (isApproved) _buildStatusBadge("Approved", const Color(0xFFF0FDF4), const Color(0xFF22C55E), Icons.verified),
          if (isRejected) _buildStatusBadge("Rejected", const Color(0xFFFEF2F2), const Color(0xFFEF4444), Icons.cancel),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMainCard(),
            const SizedBox(height: 16),
            _buildDescriptionBox(),
            
            // 1. Conditional Journey & Status (ONLY for My Accepted or Completed tasks)
            if (isAcceptedByMe) ...[
              const SizedBox(height: 24),
              _buildJourneySection(isApproved, isRejected),
              if (!isCompleted) ...[
                const SizedBox(height: 24),
                _buildAcceptedBanner(),
                const SizedBox(height: 12),
                _buildTimeLeftBanner(),
              ],
            ],

            if (isApproved) ...[
              const SizedBox(height: 24),
              _buildApprovedBanner(),
            ],
            if (isRejected) ...[
              const SizedBox(height: 24),
              _buildRejectedBanner(),
            ],

            if (isCompleted && isAcceptedByMe) ...[
              const SizedBox(height: 24),
              const Text("Your Submission", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              const SizedBox(height: 16),
              _buildSubmissionDetailCard(
                title: "Interest Level",
                icon: Icons.emoji_emotions_outlined,
                iconColor: Colors.pinkAccent,
                borderColor: Colors.pink.withValues(alpha: 0.1),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Text(
                        widget.task.customerIntent == "Very Interested" ? "😃" :
                        widget.task.customerIntent == "Not Interested" ? "😡" :
                        widget.task.customerIntent == "Interested" ? "🙂" : "😐", 
                        style: const TextStyle(fontSize: 18)
                      ),
                      const SizedBox(width: 12),
                      Text(widget.task.customerIntent ?? "Interested", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildSubmissionDetailCard(
                title: "Client Feedback",
                icon: Icons.chat_bubble_outline,
                iconColor: Colors.teal,
                borderColor: Colors.teal.withValues(alpha: 0.1),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(widget.task.objections ?? "No feedback provided", style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.5)),
                ),
              ),
              const SizedBox(height: 16),
              _buildSubmissionDetailCard(
                title: "Location",
                icon: Icons.location_on_outlined,
                iconColor: Colors.blue,
                borderColor: Colors.blue.withValues(alpha: 0.1),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Delhi Noida, 110059", // Simulated address
                          style: TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w500),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          minimumSize: const Size(80, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("View On Map", style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildSubmissionDetailCard(
                title: "Uploaded Photo",
                icon: Icons.image_outlined,
                iconColor: Colors.orange,
                borderColor: Colors.orange.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    if (widget.task.selfieUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(widget.task.selfieUrl!, width: 100, height: 100, fit: BoxFit.cover),
                      ),
                    const SizedBox(width: 8),
                    if (widget.task.selfieUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(widget.task.selfieUrl!, width: 100, height: 100, fit: BoxFit.cover),
                      ),
                  ],
                ),
              ),
            ],
            
            // 2. Standard Information (Always visible, but moved down)
            const SizedBox(height: 24),
            _buildInfoSection(),
            const SizedBox(height: 24),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Divider(height: 1, color: Color(0xFFE2E8F0))),
            const SizedBox(height: 24),
            _buildStepsSection(),
            const SizedBox(height: 24),
            _buildLocationSection(),
            const SizedBox(height: 24),
            _buildRequirementsSection(),
          ],
        ),
      ),

      bottomSheet: !isCompleted ? Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5))],
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (isAcceptedByMe) {
                    _showCancelDialog(context);
                  } else {
                    _showSkipDialog(context);
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFF6A00), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(0, 35),
                ),
                child: Text(isAcceptedByMe ? "Cancel" : "Skip", style: const TextStyle(color: Color(0xFFFF6A00), fontWeight: FontWeight.w600, fontSize: 16)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (isAcceptedByMe) {
                    Navigator.push(context, MaterialPageRoute(builder: (c) => CompleteTaskSelectionScreen(task: widget.task)));
                  } else {
                    Provider.of<TaskProvider>(context, listen: false).acceptTask(widget.task.id, userId!);
                    Navigator.pop(context, "accepted");
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:isAcceptedByMe ?  const Color(0xFF00803E):const Color(0xFFFF6A00),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(0, 35),
                  elevation: 0,
                ),
                child: Text(isAcceptedByMe ? "Complete" : "Accept Task", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
              ),
            ),
          ],
        ),
      ) : null,
    );
  }

  Widget _buildStatusBadge(String text, Color bg, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(widget.task.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontFamily: 'Manrope')),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFFF9F0A), borderRadius: BorderRadius.circular(100)),
                child: Row(
                  children: [
                    const Icon(Icons.stars, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text("${widget.task.credits.toInt()} Credits", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              widget.task.imageUrl, 
              width: double.infinity, height: 160, fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(height: 160, color: Colors.grey.shade100, child: const Icon(Icons.image_outlined, size: 40, color: Colors.grey))
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionBox() {
    return Container(
      width: double.infinity,
      height: 66,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), 
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        widget.task.description,
        style: const TextStyle(color: Color(0xFF475569), fontSize: 12, height: 1.5),
      ),
    );
  }

  Widget _buildJourneySection(bool isApproved, bool isRejected) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Task Journey", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          const DottedDivider(),
          const SizedBox(height: 16),
          _buildJourneyItem(Icons.check_circle_outline, "Created", widget.task.startDate, Colors.grey),
          const SizedBox(height: 16),
          _buildJourneyItem(Icons.near_me_outlined, "Accepted", widget.task.acceptedAt ?? DateTime.now(), const Color(0xFF008744)),
          const SizedBox(height: 16),
          _buildJourneyItem(Icons.assignment_turned_in_outlined, "Submitted", widget.task.submittedAt ?? DateTime.now(), const Color(0xFF8B5CF6)),
          if (isApproved) ...[
            const SizedBox(height: 16),
            _buildJourneyItem(Icons.verified_outlined, "Approved", widget.task.approvedAt ?? DateTime.now(), const Color(0xFF008744)),
          ],
          if (isRejected) ...[
            const SizedBox(height: 16),
            _buildJourneyItem(Icons.cancel_outlined, "Rejected", widget.task.rejectedAt ?? DateTime.now(), const Color(0xFFEF4444)),
          ],
        ],
      ),
    );
  }

  Widget _buildJourneyItem(IconData icon, String label, DateTime date, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(dateFormat.format(date), style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildApprovedBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFF0FDF4), shape: BoxShape.circle),
                child: const Icon(Icons.verified, color: Color(0xFF22C55E), size: 20),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Congratulation !", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  Text("Your submission has been approved...", style: TextStyle(fontSize: 12, color: Colors.black38)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFF9F0A).withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars, color: Color(0xFFFF9F0A), size: 20),
                const SizedBox(width: 12),
                Text("+${widget.task.credits.toInt()} Credits Earned", style: const TextStyle(color: Color(0xFF008744), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2), 
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.2), style: BorderStyle.solid),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.cancel, color: Color(0xFFEF4444), size: 20),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Submission Rejected", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFB91C1C))),
                  Text("Your submission has been rejected...", style: TextStyle(fontSize: 12, color: Colors.black38)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Reason for Rejection:", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Text(
                  widget.task.rejectionReason ?? "No reason provided",
                  style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionDetailCard({required String title, String? subtitle, required IconData icon, required Color iconColor, required Color borderColor, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              const Text(" *", style: TextStyle(color: Colors.red)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildAcceptedBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, color: Color(0xFF22C55E), size: 18),
          const SizedBox(width: 12),
          Text(
            "Accepted On ${dateFormat.format(widget.task.acceptedAt ?? DateTime.now())}",
            style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeLeftBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: Color(0xFF3B82F6), size: 20),
          const SizedBox(width: 12),
          const Text("Time Left 2d : 12h : 35s", style: TextStyle(color: Color(0xFF3B82F6), fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          _buildSectionHeader("Information", Icons.track_changes_outlined, Colors.orange),
          const SizedBox(height: 8),
          const DottedDivider(),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today, "Start Date", dateFormat.format(widget.task.startDate), const Color(0xFF22C55E),const Color(0xFF22C55E)),
          const SizedBox(height: 8),
          const DottedDivider(),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.access_time, "End Date", dateFormat.format(widget.task.endDate), Colors.red,Colors.red),
          const SizedBox(height: 8),
          const DottedDivider(),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.label_outline, "Category", widget.task.category, Colors.blue,Colors.blue),
        ],
      ),
    );
  }

  Widget _buildStepsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("What You Need To Do!", Icons.track_changes_outlined, Colors.purple),
          const SizedBox(height: 16),
          const DottedDivider(),
          const SizedBox(height: 16),
          ...widget.task.steps.asMap().entries.map((e) => _buildStepItem(e.key + 1, e.value)),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader("Location", Icons.location_on_outlined, const Color(0xFFEF4444)),
              Row(
                children: [
                  const Icon(Icons.my_location_outlined, size: 18, color: Color(0xFF8B5CF6)),
                  const SizedBox(width: 6),
                  Text(
                    "Radius ${widget.task.locationRadius.toInt()} km", 
                    style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 13, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const DottedDivider(),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Map Background
                Image.asset(
                  "assets/images/map.png",
                  width: double.infinity, height: 180, 
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 180, color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.map_outlined, color: Colors.grey, size: 40),
                  ),
                ),
                // Radius Circle Overlay
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF6A00).withValues(alpha: 0.1),
                        border: Border.all(color: const Color(0xFFFF6A00), width: 1.5, style: BorderStyle.solid),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.location_on, color: Color(0xFFFF6A00), size: 16),
                        ),
                      ),
                    ),
                  ),
                ),
                // View Full Map Button
                Positioned(
                  bottom: 4, right: 10,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6A00),
                      minimumSize: const Size(100, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 4,
                    ),
                    child: const Text("View Full Map", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white,fontFamily: 'Manrope')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFFFEDD5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("Important Requirement", Icons.star_border, Colors.orange),
          const SizedBox(height: 16),
          ...widget.task.requirements.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
                Expanded(child: Text(r, style: const TextStyle(color: Color(0xFF475569), fontSize: 13))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color iconColor , Color labelColor) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: labelColor, fontSize: 14, fontFamily: 'Manrope', fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStepItem(int num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20, height: 20,
            decoration: const BoxDecoration(color: Color(0xFFFF6A00), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text("$num", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF475569), fontSize: 13))),
        ],
      ),
    );
  }

  void _showSkipDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Skip Task?"),
        content: const Text("Are you sure you want to skip this task? It will be removed from your view."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, "skipped"); 
            }, 
            child: const Text("Skip", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Cancel Task?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to cancel this task? It will be moved back to the available pool."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("No", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, "cancelled"); 
            }, 
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }
}
