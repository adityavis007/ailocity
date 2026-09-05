import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../models/enums.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../widgets/dotted_divider.dart';
import 'task_details_screen.dart';
import 'complete_task_selection_screen.dart';

class AgentTasksScreen extends StatefulWidget {
  const AgentTasksScreen({super.key});

  @override
  State<AgentTasksScreen> createState() => _AgentTasksScreenState();
}

class _AgentTasksScreenState extends State<AgentTasksScreen> with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _completedTabController;
  String _selectedDateFilter = "Today";
  DateTime? _customDate;
  final Set<String> _skippedTaskIds = {}; 

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 3, vsync: this);
    _mainTabController.addListener(() => setState(() {}));
    _completedTabController = TabController(length: 3, vsync: this);
    _completedTabController.addListener(() {
      if (!_completedTabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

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
        _selectedDateFilter = "Custom";
      });
    }
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _completedTabController.dispose();
    super.dispose();
  }

  void _handleCancel(String taskId) {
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
              setState(() => _skippedTaskIds.add(taskId)); 
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Task Cancelled")));
            }, 
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }

  void _handleSkip(String taskId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Skip Task?"),
        content: const Text("Are you sure you want to skip this task? It will be removed from your view."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() => _skippedTaskIds.add(taskId));
              Navigator.pop(ctx);
            }, 
            child: const Text("Skip", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }

  void _handleAccept(TaskModel task) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    await taskProvider.acceptTask(task.id, auth.currentUser!.uid);
    if (!mounted) return;
    _mainTabController.animateTo(1); 
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Task Accepted Successfully!")));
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
        title: const Text(
          "Campaign Task",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontFamily: "Manrope")
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFF6A00).withValues(alpha: 0.2))),
              child: const Icon(Icons.filter_list_alt, color: Color(0xFFFF6A00), size: 18),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: dbService.streamTasks(),
        builder: (context, snapshot) {
          final tasks = snapshot.data ?? [];
          return Column(
            children: [
              Container(
                color: const Color(0xFFF9FAFA),
                child: Column(
                  children: [
                    const Divider(height: 1, color: Color(0xFFF1F5F9)), 
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 12),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(100), border: Border.all(color: const Color(0xFFE2E8F0))),
                        child: TabBar(
                          controller: _mainTabController,
                          indicator: BoxDecoration(color: const Color(0xFFFF6A00), borderRadius: BorderRadius.circular(100)),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                          labelColor: Colors.white,
                          unselectedLabelColor: const Color(0xFF64748B),
                          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          tabs: const [Tab(text: "Tasks"), Tab(text: "Accepted"), Tab(text: "Completed")],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _mainTabController,
                  children: [
                    _buildTaskTab(tasks, TaskStatus.available, user?.uid),
                    _buildTaskTab(tasks, TaskStatus.accepted, user?.uid),
                    _buildCompletedTab(tasks, user?.uid),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskTab(List<TaskModel> allTasks, TaskStatus status, String? userId) {
    List<TaskModel> filtered = allTasks.where((t) {
      if (_skippedTaskIds.contains(t.id)) return false;

      // 1. Status Filter
      bool statusMatch = false;
      if (status == TaskStatus.available) {
        statusMatch = t.status == TaskStatus.available || (t.status == TaskStatus.accepted && t.assignedAgentId != userId);
      } else {
        statusMatch = t.status == TaskStatus.accepted && t.assignedAgentId == userId;
      }
      if (!statusMatch) return false;

      // 2. Date Filter
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final taskDate = DateTime(t.startDate.year, t.startDate.month, t.startDate.day);
      final taskEndDate = DateTime(t.endDate.year, t.endDate.month, t.endDate.day);

      if (_selectedDateFilter == "Today") {
        return !taskDate.isAfter(today) && !taskEndDate.isBefore(today);
      } else if (_selectedDateFilter == "Yesterday") {
        final yesterday = today.subtract(const Duration(days: 1));
        return !taskDate.isAfter(yesterday) && !taskEndDate.isBefore(yesterday);
      } else if (_selectedDateFilter == "This Week") {
        final weekday = today.weekday;
        final startOfWeek = today.subtract(Duration(days: weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return !taskEndDate.isBefore(startOfWeek) && !taskDate.isAfter(endOfWeek);
      } else if (_selectedDateFilter == "Custom" && _customDate != null) {
        final target = DateTime(_customDate!.year, _customDate!.month, _customDate!.day);
        return !taskDate.isAfter(target) && !taskEndDate.isBefore(target);
      }

      return true;
    }).toList();

    return Column(
      children: [
        _buildDateFilterRow(),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: DottedDivider()),
        Expanded(
          child: filtered.isEmpty 
            ? _buildEmptyState(status == TaskStatus.available ? "No Tasks Available" : "No Accepted Tasks")
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filtered.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) => _TaskCard(
                  task: filtered[index],
                  onSkip: status == TaskStatus.available ? () => _handleSkip(filtered[index].id) : () => _handleCancel(filtered[index].id),
                  onAccept: () => _handleAccept(filtered[index]),
                  isAcceptedView: status == TaskStatus.accepted,
                ),
              ),
        ),
      ],
    );
  }

  Widget _buildCompletedTab(List<TaskModel> allTasks, String? userId) {
    final pendingCount = allTasks.where((t) => t.status == TaskStatus.submitted && t.assignedAgentId == userId).length;
    final approvedCount = allTasks.where((t) => t.status == TaskStatus.approved && t.assignedAgentId == userId).length;
    final rejectedCount = allTasks.where((t) => t.status == TaskStatus.rejected && t.assignedAgentId == userId).length;

    return Column(
      children: [
        Container(
          color: const Color(0xFFF9FAFA),
          padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
          child: Container(
            height: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(100)),
            child: TabBar(
              controller: _completedTabController,
              indicator: BoxDecoration(color: const Color(0xFF008744), borderRadius: BorderRadius.circular(100)),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF64748B),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              tabs: [
                Tab(child: Text("Pending ($pendingCount)", style: const TextStyle(fontFamily: 'Manrope'))),
                Tab(child: Text("Approved ($approvedCount)", style: const TextStyle(fontFamily: 'Manrope'))),
                Tab(child: Text("Rejected ($rejectedCount)", style: const TextStyle(fontFamily: 'Manrope'))),
              ],
            ),
          ),
        ),
        _buildDateFilterRow(),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: DottedDivider()),
        Expanded(
          child: TabBarView(
            controller: _completedTabController,
            children: [
              _buildFilteredTaskList(allTasks, TaskStatus.submitted, userId),
              _buildFilteredTaskList(allTasks, TaskStatus.approved, userId),
              _buildFilteredTaskList(allTasks, TaskStatus.rejected, userId),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilteredTaskList(List<TaskModel> allTasks, TaskStatus status, String? userId) {
    final filtered = allTasks.where((t) {
      if (_skippedTaskIds.contains(t.id)) return false;

      // 1. Status Filter
      if (t.status != status || t.assignedAgentId != userId) return false;

      // 2. Date Filter based on status
      DateTime? relevantDate;
      if (status == TaskStatus.submitted) relevantDate = t.submittedAt;
      else if (status == TaskStatus.approved) relevantDate = t.approvedAt;
      else if (status == TaskStatus.rejected) relevantDate = t.rejectedAt;
      
      // Fallback to startDate if relevantDate is null (though it shouldn't be for these statuses)
      final checkDate = relevantDate ?? t.startDate;
      final targetDate = DateTime(checkDate.year, checkDate.month, checkDate.day);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (_selectedDateFilter == "Today") {
        return targetDate.isAtSameMomentAs(today);
      } else if (_selectedDateFilter == "Yesterday") {
        final yesterday = today.subtract(const Duration(days: 1));
        return targetDate.isAtSameMomentAs(yesterday);
      } else if (_selectedDateFilter == "This Week") {
        final weekday = today.weekday;
        final startOfWeek = today.subtract(Duration(days: weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return !targetDate.isBefore(startOfWeek) && !targetDate.isAfter(endOfWeek);
      } else if (_selectedDateFilter == "Custom" && _customDate != null) {
        final target = DateTime(_customDate!.year, _customDate!.month, _customDate!.day);
        return targetDate.isAtSameMomentAs(target);
      }

      return true;
    }).toList();
    if (filtered.isEmpty) return _buildEmptyState("No ${status.name} tasks");
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _TaskCard(
        task: filtered[index],
        isCompletedView: true,
      ),
    );
  }

  Widget _buildDateFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildDateChip("Today"),
                  const SizedBox(width: 8),
                  _buildDateChip("Yesterday"),
                  const SizedBox(width: 8),
                  _buildDateChip("This Week"),
                  if (_customDate != null) ...[
                    const SizedBox(width: 8),
                    _buildDateChip(DateFormat('dd/MM').format(_customDate!), isCustom: true),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showCalendar,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFF6A00).withValues(alpha: 0.2), width: 1)),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6A00), 
                  shape: BoxShape.circle, 
                  boxShadow: [BoxShadow(color: Color(0x4DFF6A00), blurRadius: 8, offset: Offset(0, 4))]
                ),
                child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip(String label, {bool isCustom = false}) {
    bool isSelected = isCustom ? _selectedDateFilter == "Custom" : _selectedDateFilter == label;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedDateFilter = isCustom ? "Custom" : label;
        if (!isCustom) _customDate = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6A00) : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFFF6A00).withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.assignment_late_outlined, size: 48, color: Colors.black12),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: Colors.black26, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onSkip;
  final VoidCallback? onAccept;
  final bool isAcceptedView;
  final bool isCompletedView;
  
  const _TaskCard({
    required this.task,
    this.onSkip,
    this.onAccept,
    this.isAcceptedView = false,
    this.isCompletedView = false,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MMM.yyyy - hh:mm a');

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(context, MaterialPageRoute(builder: (c) => TaskDetailsScreen(task: task)));
        if (result == "skipped" || result == "cancelled") {
          onSkip?.call();
        } else if (result == "accepted") {
          onAccept?.call();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), letterSpacing: -0.4))),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFFF9F0A), borderRadius: BorderRadius.circular(100)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.stars, color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        FittedBox(child: Text("${task.credits.toInt()} Credits", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(task.imageUrl, width: 107, height: 154, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 110, height: 130, color: const Color(0xFFF1F5F9), child: const Icon(Icons.image_outlined, color: Colors.grey))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                          child: Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4)),
                        ),
                        const SizedBox(height: 12),
                        if (!isCompletedView)
                        Row(
                          children: [
                            Text(isAcceptedView ? "Accepted On " : "Start Date ", style: const TextStyle(fontSize: 13, color: Color(0xFF008744), fontWeight: FontWeight.bold)),
                            Expanded(child: FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text(dateFormat.format(isAcceptedView ? (task.acceptedAt ?? DateTime.now()) : task.startDate), style: const TextStyle(fontSize: 12, color: Color(0xFF008744))))),
                          ],
                        ),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: DottedDivider()),
                        if (!isAcceptedView && !isCompletedView)
                        Row(
                          children: [
                            const Text("End Date ", style: TextStyle(fontSize: 13, color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                            Expanded(child: FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text(dateFormat.format(task.endDate), style: const TextStyle(fontSize: 12, color: Color(0xFFEF4444))))),
                          ],
                        ),
                        if (isAcceptedView) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(100)),
                            child: const Text("Time left: 2d : 12h : 11m : 35s", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                        if (isCompletedView) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: task.status == TaskStatus.submitted ? const Color(0xFFF5F3FF) : (task.status == TaskStatus.approved ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2)),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: (task.status == TaskStatus.submitted ? const Color(0xFF8B5CF6) : (task.status == TaskStatus.approved ? const Color(0xFF22C55E) : const Color(0xFFEF4444))).withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(task.status == TaskStatus.submitted ? Icons.manage_search_rounded : (task.status == TaskStatus.approved ? Icons.verified : Icons.cancel), color: task.status == TaskStatus.submitted ? const Color(0xFF8B5CF6) : (task.status == TaskStatus.approved ? const Color(0xFF22C55E) : const Color(0xFFEF4444)), size: 14),
                                const SizedBox(width: 6),
                                Text(task.status == TaskStatus.submitted ? "Under Review" : task.status.name.toUpperCase(), style: TextStyle(color: task.status == TaskStatus.submitted ? const Color(0xFF8B5CF6) : (task.status == TaskStatus.approved ? const Color(0xFF22C55E) : const Color(0xFFEF4444)), fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(task.status == TaskStatus.submitted ? "Submitted On ${dateFormat.format(task.submittedAt ?? DateTime.now())}" : (task.status == TaskStatus.approved ? "Approved On ${dateFormat.format(task.approvedAt ?? DateTime.now())}" : "Rejected On ${dateFormat.format(task.rejectedAt ?? DateTime.now())}"), style: TextStyle(color: task.status == TaskStatus.rejected ? const Color(0xFFEF4444) : const Color(0xFF008744), fontSize: 11, fontWeight: FontWeight.bold)),
                          if (task.status == TaskStatus.approved) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.2), style: BorderStyle.solid)),
                              child: Row(
                                children: [
                                  const Icon(Icons.stars, color: Color(0xFFFF9F0A), size: 18),
                                  const SizedBox(width: 8),
                                  Text("+${task.credits.toInt()} Credits Earned", style: const TextStyle(color: Color(0xFF008744), fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ],
                        if (!isCompletedView)
                        const Divider(color: Color(0xFFD0D6DD),),
                        if (!isCompletedView)

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isAcceptedView ? onSkip : onSkip,
                                style: OutlinedButton.styleFrom(side: BorderSide(color: isAcceptedView ? const Color(0xFFEF4444) : const Color(0xFFFF6A00), width: 1.2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), padding: EdgeInsets.zero, minimumSize: const Size(40, 24), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                child: FittedBox(fit: BoxFit.scaleDown, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(isAcceptedView ? "Cancel" : "Skip", style: TextStyle(color: isAcceptedView ? const Color(0xFFEF4444) : const Color(0xFFFF6A00), fontWeight: FontWeight.w500, fontSize: 12)))),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isAcceptedView ? () => Navigator.push(context, MaterialPageRoute(builder: (c) => CompleteTaskSelectionScreen(task: task))) : onAccept,
                                style: ElevatedButton.styleFrom(backgroundColor: isAcceptedView ? const Color(0xFF008744) : const Color(0xFFFF6A00), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), padding: EdgeInsets.zero, minimumSize: const Size(200, 24), elevation: 0, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                child: FittedBox(fit: BoxFit.scaleDown, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(isAcceptedView ? "Complete" : "Accept Task", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 12)))),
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
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
