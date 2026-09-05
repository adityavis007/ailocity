import 'package:ailocity/screens/training_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/campaign.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/training_model.dart';
import '../widgets/training_required_bottom_sheet.dart';
import '../widgets/dotted_divider.dart';
import '../widgets/ticket_clipper.dart';
import 'agent_tasks_screen.dart';
import 'submit_task_screen.dart';
import 'training_detail_screen.dart';

class CampaignDetailsScreen extends StatefulWidget {
  final Campaign campaign;

  const CampaignDetailsScreen({super.key, required this.campaign});

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  bool _isRegistering = false;

  void _handleAction(BuildContext context, bool isRegistered, bool isTrainingCompleted, String userId) async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    
    if (!isRegistered) {
      if (!isTrainingCompleted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => TrainingRequiredBottomSheet(trainingId: widget.campaign.trainingId),
        );
      } else {
        setState(() => _isRegistering = true);
        try {
          await db.registerForCampaign(widget.campaign.id, userId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registered Successfully!")));
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
          }
        } finally {
          if (mounted) setState(() => _isRegistering = false);
        }
      }
    } else {
      if (!isTrainingCompleted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => TrainingRequiredBottomSheet(trainingId: widget.campaign.trainingId),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AgentTasksScreen())
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final db = Provider.of<DatabaseService>(context);
    final user = auth.currentUser;
    final userId = user?.uid ?? "";
    
    final bool isRegistered = widget.campaign.registeredUsers.contains(userId);
    final dateFormat = DateFormat('dd.MMM.yyyy - hh:mm a');

    return StreamBuilder<List<TrainingModuleModel>>(
      stream: db.streamTrainingModules(null),
      builder: (context, modulesSnapshot) {
        final allModules = modulesSnapshot.data ?? [];

        return StreamBuilder<Set<String>>(
          stream: userId.isEmpty ? Stream.value({}) : db.streamCompletedTrainings(userId),
          builder: (context, completedSnapshot) {
            final completedTrainings = completedSnapshot.data ?? {};
            
            bool isTrainingDone = widget.campaign.trainingId == null || 
                                       completedTrainings.contains(widget.campaign.trainingId);

            // Special requirement check
            if (widget.campaign.description.contains("succulent green leaf")) {
              bool parleGDone = false;
              bool patanjaliDone = false;

              for (var module in allModules) {
                if (completedTrainings.contains(module.id)) {
                  if (module.title.toLowerCase().contains("parle-g")) parleGDone = true;
                  if (module.title.toLowerCase().contains("patanjali")) patanjaliDone = true;
                }
              }
              isTrainingDone = parleGDone && patanjaliDone;
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              appBar: AppBar(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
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
                  "Campaign Details",
                  style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Manrope'),
                ),
                centerTitle: false,
              ),
              body: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.campaign.title,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF008744),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    "ACTIVE",
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: widget.campaign.imageUrl.isEmpty || !widget.campaign.imageUrl.startsWith("http")
                                    ? Container(
                                        width: double.infinity,
                                        height: 180,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                                      )
                                    : Image.network(
                                        widget.campaign.imageUrl,
                                        width: double.infinity,
                                        height: 154,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          width: double.infinity,
                                          height: 154,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                                        ),
                                      ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3B82F6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: RichText(
                                      text: const TextSpan(
                                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                        children: [
                                          TextSpan(text: "Time left: 28d : 12h : 11m : "),
                                          TextSpan(text: "35s", style: TextStyle(color: Color(0xFFFF6A00))),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _buildDateItem("Start Date", dateFormat.format(widget.campaign.startDate), Icons.calendar_today_outlined, const Color(0xFF008744))),
                          Container(height: 40, width: 1, color: const Color(0xFFF1F5F9)),
                          const SizedBox(width: 15,),
                          Expanded(child: _buildDateItem("End Date", dateFormat.format(widget.campaign.endDate), Icons.calendar_today_outlined, Colors.red)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildRewardTicket(),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader("Goal", Icons.track_changes_outlined, Colors.purple),
                          const SizedBox(height: 7),
                          Text(
                            "Help introduce ${widget.campaign.brandName} to potential customers and highlight its key benefits.",
                            style: const TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
                          ),
                          const SizedBox(height: 10),
                          const DottedDivider(),
                          const SizedBox(height: 10),
                          _buildSectionHeader("About", Icons.info_outline, Colors.blue),
                          const SizedBox(height: 7),
                          Text(
                            widget.campaign.description,
                            style: const TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader("Training", Icons.school_outlined, Colors.orange),
                          const SizedBox(height: 7),
                          const Text(
                            "Learn about the product, its benefits, and how to complete campaign tasks effectively.",
                            style: TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () async {
                              if (widget.campaign.trainingId != null) {
                                final db = Provider.of<DatabaseService>(context, listen: false);
                                final module = await db.getTrainingModuleById(widget.campaign.trainingId!);
                                if (module != null && mounted) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (c) => TrainingDetailScreen(module: module)),
                                  );
                                }else{
                                  Navigator.push(context, MaterialPageRoute(builder: (c) => const TrainingScreen()));
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6A00),
                              minimumSize: const Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("View Training", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                SizedBox(width: 8),
                                Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader("Terms & Condition", Icons.assignment_outlined, const Color(0xFF008744)),
                          const SizedBox(height: 7),
                          const Text(
                            "Review the campaign guidelines, requirements, and important rules before completing tasks.",
                            style: TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              bottomSheet: Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: ElevatedButton(
                  onPressed: _isRegistering ? null : () => _handleAction(context, isRegistered, isTrainingDone, userId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6A00),
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isRegistering 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isRegistered ? "View Tasks" : "Register", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDateItem(String title, String date, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  Widget _buildRewardTicket() {
    return ClipPath(
      clipper: TicketClipper(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          border: Border.all(color: const Color(0xFFFFEDD5)),
          borderRadius: BorderRadius.circular(4)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Task Reward", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.stars, color: Color(0xFFFFD700), size: 20),
                const SizedBox(width: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Color(0xFF475569), fontSize: 14),
                    children: [
                      TextSpan(text: "${widget.campaign.creditsPerTask} ", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const TextSpan(text: "Credits per task"),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
