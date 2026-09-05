import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/training_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/campaign.dart';
import '../widgets/training_required_bottom_sheet.dart';
import '../widgets/dotted_divider.dart';
import 'campaign_details_screen.dart';

class CampaignListScreen extends StatefulWidget {
  const CampaignListScreen({super.key});

  @override
  State<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends State<CampaignListScreen> {
  bool isNewSelected = true;
  String selectedFilter = "Today";
  String selectedRegisteredFilter = "Active";
  DateTime? _customDate;

  Future<void> _showCalendar() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF6A00),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customDate = picked;
        selectedFilter = "Custom";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Text(
          "Campaign",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
            fontFamily: "Manrope",
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
            // Tab Switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 40,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    _buildTab("New", isNewSelected, () => setState(() => isNewSelected = true)),
                    _buildTab("Registered", !isNewSelected, () => setState(() => isNewSelected = false)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 5),

            // Main List with Stream
            Expanded(
              child: user == null
                  ? const Center(child: Text("Please login to see campaigns"))
                  : StreamBuilder<List<TrainingModuleModel>>(
                      stream: dbService.streamTrainingModules(null),
                      builder: (context, modulesSnapshot) {
                        final allModules = modulesSnapshot.data ?? [];
                        
                        return StreamBuilder<Set<String>>(
                          stream: dbService.streamCompletedTrainings(user.uid),
                          builder: (context, completedSnapshot) {
                            final completedTrainings = completedSnapshot.data ?? {};
                            
                            return StreamBuilder<List<Campaign>>(
                              stream: dbService.streamCampaigns(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(color: Color(0xFFFF6A00)),
                                  );
                                }

                                final allCampaigns = snapshot.data ?? [];
                                final userId = user.uid;

                                // Dynamic Counts
                                int activeCount = 0;
                                int expiredCount = 0;
                                for (var c in allCampaigns) {
                                  if (c.registeredUsers.contains(userId)) {
                                    if (DateTime.now().isAfter(c.endDate)) {
                                      expiredCount++;
                                    } else {
                                      activeCount++;
                                    }
                                  }
                                }

                                // Filtering
                                List<Campaign> filtered = allCampaigns.where((c) {
                                  // 1. Tab & Status Filter
                                  bool isRegistered = c.registeredUsers.contains(userId);
                                  if (isNewSelected) {
                                    if (isRegistered) return false;
                                  } else {
                                    if (!isRegistered) return false;
                                    bool isExpired = DateTime.now().isAfter(c.endDate);
                                    if (selectedRegisteredFilter == "Active" && isExpired) return false;
                                    if (selectedRegisteredFilter == "Expired" && !isExpired) return false;
                                  }

                                  // 2. Date Filter
                                  final now = DateTime.now();
                                  final today = DateTime(now.year, now.month, now.day);
                                  final campaignDate = DateTime(c.startDate.year, c.startDate.month, c.startDate.day);

                                  if (selectedFilter == "Today") {
                                    // Inclusive of Today (Start date is today or before AND end date is today or after)
                                    final campaignEndDate = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
                                    return !campaignDate.isAfter(today) && !campaignEndDate.isBefore(today);
                                  } else if (selectedFilter == "Yesterday") {
                                    final yesterday = today.subtract(const Duration(days: 1));
                                    final campaignEndDate = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
                                    return !campaignDate.isAfter(yesterday) && !campaignEndDate.isBefore(yesterday);
                                  } else if (selectedFilter == "This Week") {
                                    // Broaden to show anything active during this week
                                    final weekday = today.weekday;
                                    final startOfWeek = today.subtract(Duration(days: weekday - 1));
                                    final endOfWeek = startOfWeek.add(const Duration(days: 6));
                                    final campaignEndDate = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
                                    
                                    return !campaignEndDate.isBefore(startOfWeek) && !campaignDate.isAfter(endOfWeek);
                                  } else if (selectedFilter == "Custom" && _customDate != null) {
                                    final target = DateTime(_customDate!.year, _customDate!.month, _customDate!.day);
                                    final campaignEndDate = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
                                    return !campaignDate.isAfter(target) && !campaignEndDate.isBefore(target);
                                  }
                                  return true;
                                }).toList();

                                return Column(
                                  children: [
                                    if (!isNewSelected)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                                        child: Container(
                                          height: 36,
                                          padding: const EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(100),
                                            border: Border.all(color: const Color(0xFFE2E8F0)),
                                          ),
                                          child: Row(
                                            children: [
                                              _buildRegisteredTab("Active", activeCount, selectedRegisteredFilter == "Active", const Color(0xFF008744)),
                                              _buildRegisteredTab("Expired", expiredCount, selectedRegisteredFilter == "Expired", const Color(0xFF94A3B8)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    
                                    // Sub-Filter Row
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                children: [
                                                  _buildFilterChip("Today"),
                                                  const SizedBox(width: 5),
                                                  _buildFilterChip("Yesterday"),
                                                  const SizedBox(width: 5),
                                                  _buildFilterChip("This Week"),
                                                  if (_customDate != null) ...[
                                                    const SizedBox(width: 5),
                                                    _buildFilterChip(DateFormat('dd/MM').format(_customDate!), isCustom: true),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 15),
                                          _buildCalendarButton(),
                                        ],
                                      ),
                                    ),

                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 24,vertical: 2),
                                      child: DottedDivider(),
                                    ),

                                    Expanded(
                                      child: filtered.isEmpty 
                                        ? _buildEmptyState()
                                        : ListView.builder(
                                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                            itemCount: filtered.length,
                                            physics: const BouncingScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              final campaign = filtered[index];
                                              
                                              bool isDone = campaign.trainingId == null || 
                                                            completedTrainings.contains(campaign.trainingId);

                                              // Special requirement for Patanjali Aloe Vera Juice campaign
                                              if (campaign.description.contains("succulent green leaf")) {
                                                bool parleGDone = false;
                                                bool patanjaliDone = false;

                                                for (var module in allModules) {
                                                  if (completedTrainings.contains(module.id)) {
                                                    if (module.title.toLowerCase().contains("parle-g")) parleGDone = true;
                                                    if (module.title.toLowerCase().contains("patanjali")) patanjaliDone = true;
                                                  }
                                                }
                                                isDone = parleGDone && patanjaliDone;
                                              }

                                              return CampaignCard(
                                                campaign: campaign,
                                                userId: userId,
                                                isTrainingCompleted: isDone,
                                              );
                                            },
                                          ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      }
                    ),
            ),
          ],
        ),
      );
  }

  Widget _buildTab(String label, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF6A00) : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisteredTab(String label, int count, bool isSelected, Color activeColor) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedRegisteredFilter = label),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                    fontSize: 10, fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isCustom = false}) {
    bool isSelected = isCustom ? selectedFilter == "Custom" : selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() {
        selectedFilter = isCustom ? "Custom" : label;
        if (!isCustom) _customDate = null; // Reset custom date if another chip is clicked
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6A00) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFFF6A00).withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF475569),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarButton() {
    return GestureDetector(
      onTap: _showCalendar,
      child:Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFFF6A00).withOpacity(0.3)),
        ),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Color(0xFFFF6A00),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x4DFF6A00), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: const Icon(Icons.calendar_month_outlined, color: Colors.white, size: 16),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.campaign_outlined, size: 64, color: Colors.black12),
          SizedBox(height: 16),
          Text("No Campaigns Found", style: TextStyle(color: Colors.black26, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class CampaignCard extends StatelessWidget {
  final Campaign campaign;
  final String userId;
  final bool isTrainingCompleted;

  const CampaignCard({
    super.key, 
    required this.campaign, 
    required this.userId, 
    required this.isTrainingCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy - hh:mm a');
    final bool isRegistered = campaign.registeredUsers.contains(userId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => CampaignDetailsScreen(campaign: campaign)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image & Timer
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20), bottom: Radius.circular(20)),
                    child: Image.network(
                      campaign.imageUrl,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(height: 120, color: Colors.grey.shade100),
                    ),
                  ),
                ),
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(10)),
                    child: const Text(
                      "Time left: 28d : 12h : 11m : 35s",
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 4, top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(campaign.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                  const SizedBox(height: 5),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      "\"${campaign.description}\"",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF22C55E)),
                      const SizedBox(width: 6),
                      Text(dateFormat.format(campaign.startDate), style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      Container(height: 14, width: 1, color: const Color(0xFFE2E8F0)),
                      const SizedBox(width: 12),
                      const Icon(Icons.assignment_outlined, size: 15, color: Color(0xFFFF6A00)),
                      const SizedBox(width: 6),
                      Text("${campaign.taskCount} Tasks", style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.stars, color: Color(0xFFFFD700), size: 18),
                          const SizedBox(width: 6),
                          Text("${campaign.creditsPerTask} ", style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
                          Text("Credits per task", style: const TextStyle(fontSize: 13, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ElevatedButton(
                        onPressed: () {
                          // Always navigate to details screen, don't check training here
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (c) => CampaignDetailsScreen(campaign: campaign)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6A00),
                          minimumSize: const Size(100, 26),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        child: Row(
                          children: [
                            Text(isRegistered ? "Details" : "Register", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward, size: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
