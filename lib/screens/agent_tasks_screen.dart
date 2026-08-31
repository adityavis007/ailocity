import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../models/enums.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';

class AgentTasksScreen extends StatefulWidget {
  const AgentTasksScreen({super.key});

  @override
  State<AgentTasksScreen> createState() => _AgentTasksScreenState();
}

class _AgentTasksScreenState extends State<AgentTasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      if (taskProvider.tasks.isEmpty) {
        taskProvider.setTasks([
          TaskModel(id: "1", title: "Audit Lucknow Market", campaignName: "ABC Retail", payoutAmount: 200, status: TaskStatus.available),
          TaskModel(id: "2", title: "Solar Lead Generation", campaignName: "Ailocity Solar", payoutAmount: 500, status: TaskStatus.accepted),
          TaskModel(id: "3", title: "Merchant KYC", campaignName: "Paytm Business", payoutAmount: 150, status: TaskStatus.submitted),
          TaskModel(id: "4", title: "Shop Visibility Check", campaignName: "Coca Cola", payoutAmount: 100, status: TaskStatus.approved),
        ]);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Task Management", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFF97316),
          labelColor: const Color(0xFFF97316),
          unselectedLabelColor: Colors.black38,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: "Available"),
            Tab(text: "Accepted"),
            Tab(text: "Submitted"),
            Tab(text: "Completed"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _TaskList(status: TaskStatus.available),
          _TaskList(status: TaskStatus.accepted),
          _TaskList(status: TaskStatus.submitted),
          _TaskList(status: TaskStatus.approved),
        ],
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  final TaskStatus status;
  const _TaskList({required this.status});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final filteredTasks = taskProvider.tasks.where((t) => t.status == status).toList();

    if (filteredTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.black12),
            const SizedBox(height: 16),
            Text("No tasks in ${status.name}", style: const TextStyle(color: Colors.black26, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: filteredTasks.length,
      itemBuilder: (context, index) {
        return _TaskCard(task: filteredTasks[index]);
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  const _TaskCard({required this.task});

  void _showSubmissionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => _FieldVisitForm(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = task.status == TaskStatus.available;
    final isAccepted = task.status == TaskStatus.accepted;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(8)),
                child: Text(task.campaignName, style: const TextStyle(color: Color(0xFFF97316), fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              Text("₹${task.payoutAmount.toStringAsFixed(0)}", 
                style: const TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          Text(task.title, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: Colors.grey.shade400, size: 14),
              const SizedBox(width: 4),
              Text("Lucknow, Uttar Pradesh", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),
          if (isAvailable)
            ElevatedButton(
              onPressed: () {
                Provider.of<TaskProvider>(context, listen: false).updateTaskStatus(task.id, TaskStatus.accepted);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text("Accept Task", style: TextStyle(fontWeight: FontWeight.bold)),
            )
          else if (isAccepted)
            ElevatedButton(
              onPressed: () => _showSubmissionModal(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text("Start Field Visit", style: TextStyle(fontWeight: FontWeight.bold)),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (task.status == TaskStatus.submitted ? Colors.amber : Colors.green).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(task.status == TaskStatus.submitted ? Icons.hourglass_top : Icons.check_circle, 
                    color: task.status == TaskStatus.submitted ? Colors.amber : Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(task.status.name.toUpperCase(), 
                    style: TextStyle(color: task.status == TaskStatus.submitted ? Colors.amber : Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FieldVisitForm extends StatefulWidget {
  final TaskModel task;
  const _FieldVisitForm({required this.task});

  @override
  State<_FieldVisitForm> createState() => _FieldVisitFormState();
}

class _FieldVisitFormState extends State<_FieldVisitForm> {
  String? _intent;
  String? _objection;
  File? _selfie;
  Position? _capturedPosition;
  bool _isLocationLoading = false;
  bool _isSubmitting = false;
  final _objections = ["Price", "Quality", "Competitor", "Other", "None"];

  Future<void> _getLocation() async {
    setState(() => _isLocationLoading = true);
    try {
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() => _capturedPosition = pos);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Location Error: $e")));
    } finally {
      if (mounted) setState(() => _isLocationLoading = false);
    }
  }

  Future<void> _takeSelfie() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (image != null) setState(() => _selfie = File(image.path));
  }

  Future<void> _submitReport() async {
    if (_intent == null || _selfie == null || _capturedPosition == null) return;

    setState(() => _isSubmitting = true);
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);

      final imageUrl = await apiService.uploadToCloudinary(_selfie!);
      if (imageUrl == null) throw "Image upload failed";

      final success = await apiService.submitAudit(
        shopName: widget.task.title,
        feedback: _intent!,
        lat: _capturedPosition!.latitude,
        lng: _capturedPosition!.longitude,
        selfieUrl: imageUrl,
        campaignId: widget.task.campaignName,
      );

      if (success) {
        taskProvider.updateTaskStatus(
          widget.task.id, 
          TaskStatus.submitted,
          selfieUrl: imageUrl,
          latitude: _capturedPosition!.latitude,
          longitude: _capturedPosition!.longitude,
          intent: _intent,
          objection: _objection,
        );
        
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Visit submitted successfully!"), backgroundColor: Colors.green),
          );
        }
      } else {
        throw "Backend submission failed";
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Field Visit Log", style: TextStyle(color: Color(0xFF0F172A), fontSize: 24, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.black26)),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Customer Intent", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ["Interested", "Not Interested", "Undecided"].map((val) => ChoiceChip(
                      label: Text(val),
                      selected: _intent == val,
                      onSelected: (s) => setState(() => _intent = s ? val : null),
                      selectedColor: const Color(0xFFF97316),
                      labelStyle: TextStyle(color: _intent == val ? Colors.white : Colors.black54, fontWeight: FontWeight.bold),
                      backgroundColor: const Color(0xFFF8F9FA),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text("Customer Objections", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    dropdownColor: Colors.white,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                    items: _objections.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                    onChanged: (val) => setState(() => _objection = val),
                    hint: const Text("Select Objection", style: TextStyle(color: Colors.black26)),
                  ),
                  const SizedBox(height: 24),
                  const Text("Proof of Visit", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _takeSelfie,
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: _selfie != null 
                        ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.file(_selfie!, fit: BoxFit.cover))
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, color: Colors.black12, size: 48),
                              SizedBox(height: 8),
                              Text("Take Shop Selfie", style: TextStyle(color: Colors.black26, fontWeight: FontWeight.w500)),
                            ],
                          ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text("Visit Location", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11.0),

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF97316).withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _capturedPosition != null ? Icons.gps_fixed : Icons.gps_not_fixed, 
                          color: _capturedPosition != null ? const Color(0xFF22C55E) : Colors.black26
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _capturedPosition != null ? "Location Captured" : "Location Required",
                                style: TextStyle(
                                  color: _capturedPosition != null ? const Color(0xFF166534) : Colors.black45, 
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                              if (_capturedPosition != null)
                                Text(
                                  "${_capturedPosition!.latitude.toStringAsFixed(4)}, ${_capturedPosition!.longitude.toStringAsFixed(4)}",
                                  style: const TextStyle(color: Colors.black38, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        if (_isLocationLoading)
                          const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF97316)))
                        else
                          IconButton(
                            icon: Icon(Icons.refresh, color: _capturedPosition != null ? const Color(0xFF22C55E) : const Color(0xFFF97316)),
                            onPressed: _getLocation,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: (_intent != null && _selfie != null && _capturedPosition != null && !_isSubmitting) ? _submitReport : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF97316),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 64),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Text(_isSubmitting ? "UPLOADING..." : "SUBMIT VISIT REPORT", 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
