import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/database_service.dart';
import '../models/training_model.dart';
import '../models/submission.dart';
import '../models/campaign.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<String> _menuItems = [
    "Manage Brands & Training",
    "Manage Campaigns",
    "Campaign Approvals",
    "Agent & Wallet Control",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),
          // Main Content
          Expanded(
            child: _buildMainContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ailocity Admin",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 50),
          ...List.generate(_menuItems.length, (index) {
            bool isSelected = _selectedIndex == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: () => setState(() => _selectedIndex = index),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                tileColor: isSelected ? const Color(0xFFFF6A00) : Colors.transparent,
                leading: Icon(
                  _getIconForIndex(index),
                  color: isSelected ? Colors.white : Colors.white54,
                ),
                title: Text(
                  _menuItems[index],
                  style: TextStyle(color: isSelected ? Colors.white : Colors.white54, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                ),
              ),
            );
          }),
          const Spacer(),
          const Text("v1.0.5 Stable", style: TextStyle(color: Colors.white24, fontSize: 12)),
        ],
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0: return Icons.business;
      case 1: return Icons.campaign;
      case 2: return Icons.verified_user;
      case 3: return Icons.people;
      default: return Icons.dashboard;
    }
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return const _ManageBrandsTraining();
      case 1:
        return const _ManageCampaigns();
      case 2:
        return const _CampaignApprovals();
      default:
        return const Center(child: Text("Agent & Wallet Control - Coming Soon", style: TextStyle(color: Colors.black38)));
    }
  }
}

class _ManageBrandsTraining extends StatefulWidget {
  const _ManageBrandsTraining();

  @override
  State<_ManageBrandsTraining> createState() => _ManageBrandsTrainingState();
}

class _ManageBrandsTrainingState extends State<_ManageBrandsTraining> {
  // Brand Form Controllers
  final _brandNameController = TextEditingController();
  final _brandLogoController = TextEditingController();
  final _brandCategoryController = TextEditingController();

  // Module Form Controllers
  final _moduleTitleController = TextEditingController();
  final _moduleDurationController = TextEditingController();
  final _moduleDescriptionController = TextEditingController();
  final _reelUrlController = TextEditingController();
  final _noteController = TextEditingController();
  
  // Dynamic Lists for Module
  final List<String> _reelUrls = [];
  final List<String> _notes = [];
  final List<QuizQuestion> _questions = [];
  
  // Quiz Controllers
  final _qTextController = TextEditingController();
  final List<TextEditingController> _optionControllers = List.generate(4, (index) => TextEditingController());
  int _correctOptionIndex = 0;

  String? _selectedBrandId;
  bool _isUploading = false;

  Future<void> _pickAndUpload(bool isLogo) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: isLogo ? FileType.image : FileType.video,
      withData: true,
    );

    if (result != null && result.files.first.bytes != null) {
      setState(() => _isUploading = true);
      final db = Provider.of<DatabaseService>(context, listen: false);
      try {
        final fileName = "${DateTime.now().millisecondsSinceEpoch}_${result.files.first.name}";
        final url = await db.uploadFile(isLogo ? "logos" : "reels", result.files.first.bytes!, fileName);
        
        setState(() {
          if (isLogo) {
            _brandLogoController.text = url;
          } else {
            _reelUrls.add(url);
          }
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload Successful")));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload Failed: $e")));
      } finally {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BRAND MANAGER FORM
            _buildSectionHeader("Brand Manager", Icons.business_center),
            _buildCard([
              Row(
                children: [
                  Expanded(child: _buildTextField(_brandNameController, "Brand Name", Icons.badge)),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _buildTextField(_brandLogoController, "Logo URL (or upload)", Icons.image)),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => _pickAndUpload(true),
                          icon: const Icon(Icons.upload_file, color: Color(0xFFFF6A00)),
                          tooltip: "Upload from Device",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_brandCategoryController, "Category (e.g. Finance, Solar)", Icons.category),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : () async {
                  if (_brandNameController.text.isEmpty) return;
                  await db.addBrand(_brandNameController.text, _brandLogoController.text, _brandCategoryController.text);
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Brand Saved to Firestore")));
                  _brandNameController.clear(); _brandLogoController.clear(); _brandCategoryController.clear();
                },
                icon: const Icon(Icons.cloud_upload),
                label: Text(_isUploading ? "UPLOADING..." : "SAVE BRAND"),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6A00), minimumSize: const Size(200, 50)),
              ),
            ]),

            const SizedBox(height: 60),

            // 2. MODULE BUILDER FORM
            _buildSectionHeader("Module Builder", Icons.model_training),
            _buildCard([
              StreamBuilder<List<BrandModel>>(
                stream: db.streamBrands(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  return DropdownButtonFormField<String>(
                    value: _selectedBrandId,
                    decoration: _inputDecoration("Select Target Brand", Icons.business),
                    items: snapshot.data!.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (val) => setState(() => _selectedBrandId = val),
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_moduleTitleController, "Module Title", Icons.title)),
                  const SizedBox(width: 20),
                  Expanded(child: _buildTextField(_moduleDurationController, "Duration (e.g. 15 mins)", Icons.timer)),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_moduleDescriptionController, "Overview Description", Icons.description, maxLines: 3),
              
              const SizedBox(height: 32),
              _buildSubHeader("Step 1: Concept Reels (Overview)"),
              Row(
                children: [
                  Expanded(child: _buildTextField(_reelUrlController, "Paste Video URL or Upload", Icons.movie)),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _pickAndUpload(false),
                    icon: const Icon(Icons.upload_file, color: Color(0xFFFF6A00), size: 28),
                    tooltip: "Upload Video",
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      if (_reelUrlController.text.isNotEmpty) {
                        setState(() { _reelUrls.add(_reelUrlController.text); _reelUrlController.clear(); });
                      }
                    },
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF6A00), size: 32),
                    tooltip: "Add URL to List",
                  )
                ],
              ),
              const SizedBox(height: 12),
              _buildReelList(),

              const SizedBox(height: 32),
              _buildSubHeader("Step 2: Training Notes"),
              Row(
                children: [
                  Expanded(child: _buildTextField(_noteController, "Add a training point...", Icons.note_add)),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      if (_noteController.text.isNotEmpty) {
                        setState(() { _notes.add(_noteController.text); _noteController.clear(); });
                      }
                    },
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF6A00), size: 32),
                  )
                ],
              ),
              const SizedBox(height: 12),
              _buildNoteList(),

              const SizedBox(height: 32),
              _buildSubHeader("Step 3: Quiz Designer"),
              _buildQuizForm(),
              _buildQuizList(),

              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : () async {
                  if (_selectedBrandId == null || _moduleTitleController.text.isEmpty) return;
                  final module = TrainingModuleModel(
                    id: "", 
                    brandId: _selectedBrandId!,
                    title: _moduleTitleController.text,
                    duration: _moduleDurationController.text,
                    description: _moduleDescriptionController.text,
                    reelVideoUrls: _reelUrls,
                    notes: _notes,
                    questions: _questions,
                    progressPercent: 0.0,
                  );
                  await db.addTrainingModule(module);
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Module Published Successfully!")));
                  _clearModuleForm();
                },
                icon: const Icon(Icons.publish),
                label: Text(_isUploading ? "PLEASE WAIT..." : "PUBLISH TRAINING MODULE"),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), minimumSize: const Size(double.infinity, 60)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _clearModuleForm() {
    setState(() {
      _moduleTitleController.clear(); _moduleDurationController.clear(); _moduleDescriptionController.clear();
      _reelUrls.clear(); _notes.clear(); _questions.clear();
    });
  }

  Widget _buildReelList() {
    if (_reelUrls.isEmpty) return const SizedBox();
    return Column(
      children: _reelUrls.asMap().entries.map((e) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            const Icon(Icons.videocam, color: Colors.blue, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(e.value, style: const TextStyle(fontSize: 13, overflow: TextOverflow.ellipsis))),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: () => setState(() => _reelUrls.removeAt(e.key))),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildNoteList() {
    if (_notes.isEmpty) return const SizedBox();
    return Column(
      children: _notes.asMap().entries.map((e) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.orange, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(e.value, style: const TextStyle(fontSize: 14))),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: () => setState(() => _notes.removeAt(e.key))),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildQuizForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildTextField(_qTextController, "Question Text", Icons.help_outline),
          const SizedBox(height: 16),
          ...List.generate(4, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Radio<int>(value: i, groupValue: _correctOptionIndex, onChanged: (v) => setState(() => _correctOptionIndex = v!)),
                Expanded(child: _buildTextField(_optionControllers[i], "Option ${i + 1}", Icons.radio_button_off)),
              ],
            ),
          )),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              if (_qTextController.text.isEmpty) return;
              setState(() {
                _questions.add(QuizQuestion(
                  questionText: _qTextController.text,
                  options: _optionControllers.map((e) => e.text).toList(),
                  correctIndex: _correctOptionIndex,
                ));
                _qTextController.clear();
                for (var e in _optionControllers) { e.clear(); }
              });
            },
            icon: const Icon(Icons.add),
            label: const Text("ADD TO QUIZ LIST"),
          )
        ],
      ),
    );
  }

  Widget _buildQuizList() {
    return Column(
      children: _questions.map((q) => ListTile(
        title: Text(q.questionText),
        subtitle: Text("Correct: Option ${q.correctIndex + 1}"),
        trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => setState(() => _questions.remove(q))),
      )).toList(),
    );
  }
}

class _ManageCampaigns extends StatefulWidget {
  const _ManageCampaigns();

  @override
  State<_ManageCampaigns> createState() => _ManageCampaignsState();
}

class _ManageCampaignsState extends State<_ManageCampaigns> {
  final _titleController = TextEditingController();
  final _payoutController = TextEditingController();
  final _locationController = TextEditingController();
  final _descController = TextEditingController();
  final _instructController = TextEditingController();
  String? _selectedBrandId;
  String? _selectedBrandName;

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Campaign Manager", Icons.campaign),
            _buildCard([
              StreamBuilder<List<BrandModel>>(
                stream: db.streamBrands(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  return DropdownButtonFormField<String>(
                    value: _selectedBrandId,
                    decoration: _inputDecoration("Select Brand", Icons.business),
                    items: snapshot.data!.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedBrandId = val;
                        _selectedBrandName = snapshot.data!.firstWhere((b) => b.id == val).name;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(_titleController, "Campaign Title", Icons.title),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_payoutController, "Payout Per Visit (₹)", Icons.payments)),
                  const SizedBox(width: 20),
                  Expanded(child: _buildTextField(_locationController, "Target Area/Location", Icons.location_on)),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_descController, "Campaign Description", Icons.description, maxLines: 3),
              const SizedBox(height: 16),
              _buildTextField(_instructController, "Instructions for Agents", Icons.list_alt, maxLines: 5),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  if (_selectedBrandId == null || _titleController.text.isEmpty) return;
                  final campaign = Campaign(
                    id: "",
                    campaignId: "camp_${DateTime.now().millisecondsSinceEpoch}",
                    title: _titleController.text,
                    brandName: _selectedBrandName ?? "Generic",
                    payoutPerVisit: int.tryParse(_payoutController.text) ?? 0,
                    description: _descController.text,
                    status: "active",
                    location: _locationController.text,
                    instructions: _instructController.text,
                  );
                  await db.addCampaign(campaign);
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Campaign Published Live!")));
                  _clearForm();
                },
                icon: const Icon(Icons.rocket_launch),
                label: const Text("PUBLISH CAMPAIGN"),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6A00), minimumSize: const Size(double.infinity, 60)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _clearForm() {
    _titleController.clear(); _payoutController.clear(); _locationController.clear();
    _descController.clear(); _instructController.clear();
    setState(() => _selectedBrandId = null);
  }
}

class _CampaignApprovals extends StatelessWidget {
  const _CampaignApprovals();

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Pending Campaign Submissions", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Expanded(
            child: StreamBuilder<List<Submission>>(
              stream: db.streamPendingSubmissions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final subs = snapshot.data ?? [];
                if (subs.isEmpty) return const Center(child: Text("No pending approvals", style: TextStyle(color: Colors.black38)));

                return ListView.builder(
                  itemCount: subs.length,
                  itemBuilder: (context, index) {
                    final s = subs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: s.selfieUrl.isNotEmpty 
                                ? Image.network(s.selfieUrl, width: 80, height: 80, fit: BoxFit.cover)
                                : Container(width: 80, height: 80, color: Colors.grey.shade100, child: const Icon(Icons.no_photography)),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.agentName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text("Location: ${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}", style: const TextStyle(color: Colors.black54)),
                                  Text("Objections: ${s.objections}", style: const TextStyle(color: Colors.black54)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () => db.processSubmission(s.id, s.agentId, true, 20.0),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  child: const Text("APPROVE"),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: () => db.processSubmission(s.id, s.agentId, false, 0.0),
                                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                  child: const Text("REJECT"),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Common UI Helper Methods
Widget _buildSectionHeader(String title, IconData icon) {
  return Row(
    children: [
      Icon(icon, color: const Color(0xFF0F172A), size: 28),
      const SizedBox(width: 12),
      Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
    ],
  );
}

Widget _buildCard(List<Widget> children) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
  return TextField(
    controller: controller,
    maxLines: maxLines,
    decoration: _inputDecoration(label, icon),
  );
}

InputDecoration _inputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: Colors.black26),
    filled: true,
    fillColor: const Color(0xFFF8F9FA),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );
}

Widget _buildSubHeader(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
  );
}
