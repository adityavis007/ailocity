import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/database_service.dart';
import '../models/training_model.dart';
import '../models/submission.dart';
import '../models/campaign.dart';
import '../models/task_model.dart';
import '../models/enums.dart';

// Conditional import for File to avoid web crashes
import 'dart:io' as io;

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
    "Manage Tasks",
    "Campaign Approvals",
    "Agent & Wallet Control",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          _buildSidebar(),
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
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54, 
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          const Text("v1.1.0 Stable", style: TextStyle(color: Colors.white24, fontSize: 12)),
        ],
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0: return Icons.business;
      case 1: return Icons.campaign;
      case 2: return Icons.assignment;
      case 3: return Icons.verified_user;
      case 4: return Icons.people;
      default: return Icons.dashboard;
    }
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0: return _ManageBrandsTraining(key: UniqueKey());
      case 1: return _ManageCampaigns(key: UniqueKey());
      case 2: return _ManageTasks(key: UniqueKey());
      case 3: return _CampaignApprovals(key: UniqueKey());
      default: return const Center(child: Text("Feature Coming Soon..."));
    }
  }
}

class _ManageBrandsTraining extends StatefulWidget {
  const _ManageBrandsTraining({super.key});
  @override
  State<_ManageBrandsTraining> createState() => _ManageBrandsTrainingState();
}

class _ManageBrandsTrainingState extends State<_ManageBrandsTraining> {
  final _brandNameController = TextEditingController();
  final _brandLogoController = TextEditingController();
  final _brandCategoryController = TextEditingController();

  final _moduleTitleController = TextEditingController();
  final _moduleDurationController = TextEditingController();
  final _moduleDescriptionController = TextEditingController();
  final _demoVideoUrlController = TextEditingController();
  final _reelUrlController = TextEditingController();
  
  final _noteTitleController = TextEditingController();
  final _noteContentController = TextEditingController();
  
  final List<String> _reelUrls = [];
  final List<TrainingNote> _notes = [];
  final List<QuizQuestion> _questions = [];
  
  // Quiz Controllers
  final _qTextController = TextEditingController();
  final List<TextEditingController> _optionControllers = List.generate(4, (index) => TextEditingController());
  int _correctOptionIndex = 0;

  String? _selectedBrandId;
  String? _editingModuleId;
  bool _isUploading = false;

  void _editModule(TrainingModuleModel module) {
    setState(() {
      _editingModuleId = module.id;
      _selectedBrandId = module.brandId;
      _moduleTitleController.text = module.title;
      _moduleDurationController.text = module.duration;
      _moduleDescriptionController.text = module.description;
      _demoVideoUrlController.text = module.demoVideoUrl;
      _reelUrls.clear();
      _reelUrls.addAll(module.reelVideoUrls);
      _notes.clear();
      _notes.addAll(module.notes);
      _questions.clear();
      _questions.addAll(module.questions);
    });
  }

  void _clearModuleForm() {
    setState(() {
      _editingModuleId = null;
      _moduleTitleController.clear();
      _moduleDurationController.clear();
      _moduleDescriptionController.clear();
      _demoVideoUrlController.clear();
      _reelUrls.clear();
      _notes.clear();
      _questions.clear();
      _reelUrlController.clear();
      _noteTitleController.clear();
      _noteContentController.clear();
    });
  }

  Future<void> _pickAndUpload(bool isLogo, {bool isDemo = false}) async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: isLogo ? FileType.image : FileType.video,
        withData: true,
      );

      if (result != null) {
        setState(() => _isUploading = true);
        final fileName = "${DateTime.now().millisecondsSinceEpoch}_${result.files.first.name}";
        Uint8List? bytes = result.files.first.bytes;
        
        if (bytes == null && !kIsWeb && result.files.first.path != null) {
          bytes = await io.File(result.files.first.path!).readAsBytes();
        }

        if (bytes != null) {
          final url = await db.uploadFile(isLogo ? "logos" : (isDemo ? "demo_videos" : "reels"), bytes, fileName);
          setState(() {
            if (isLogo) {
              _brandLogoController.text = url;
            } else if (isDemo) {
              _demoVideoUrlController.text = url;
            } else {
              _reelUrls.add(url);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload Error: $e")));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Brand & Training Manager", Icons.business_center),
            const SizedBox(height: 20),
            _buildCard([
              const Text("Quick Setup", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  await db.seedTrainingModules();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Seed Data Added!")));
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text("SEED INITIAL MODULES"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
              ),
            ]),
            const SizedBox(height: 24),
            _buildCard([
              const Text("Add New Brand", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(_brandNameController, "Brand Name", Icons.badge),
              const SizedBox(height: 16),
              _buildTextField(_brandLogoController, "Logo URL", Icons.image),
              const SizedBox(height: 16),
              _buildTextField(_brandCategoryController, "Category", Icons.category),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_brandNameController.text.isEmpty) return;
                  await db.addBrand(_brandNameController.text, _brandLogoController.text, _brandCategoryController.text);
                  _brandNameController.clear(); _brandLogoController.clear(); _brandCategoryController.clear();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Brand Saved!")));
                },
                child: const Text("SAVE BRAND"),
              ),
            ]),

            const SizedBox(height: 60),
            _buildSectionHeader("Module Builder", Icons.model_training),
            _buildCard([
              StreamBuilder<List<BrandModel>>(
                stream: db.streamBrands(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  return DropdownButtonFormField<String>(
                    value: _selectedBrandId,
                    decoration: _inputDecoration("Target Brand", Icons.business),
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
                  Expanded(child: _buildTextField(_moduleDurationController, "Duration", Icons.timer)),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_moduleDescriptionController, "Overview Description", Icons.description, maxLines: 2),
              
              const SizedBox(height: 32),
              _buildSubHeader("Step 1: Concept Reels"),
              Row(
                children: [
                  Expanded(child: _buildTextField(_reelUrlController, "Video URL", Icons.movie)),
                  IconButton(onPressed: () => _pickAndUpload(false), icon: const Icon(Icons.upload_file, color: Color(0xFFFF6A00))),
                  IconButton(
                    onPressed: () {
                      if (_reelUrlController.text.isNotEmpty) {
                        setState(() { _reelUrls.add(_reelUrlController.text); _reelUrlController.clear(); });
                      }
                    },
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF6A00), size: 32),
                  )
                ],
              ),
              _buildReelList(),

              const SizedBox(height: 32),
              _buildSubHeader("Step 2: Training Notes"),
              _buildCard([
                _buildTextField(_noteTitleController, "Question / Header", Icons.help_outline),
                const SizedBox(height: 12),
                _buildTextField(_noteContentController, "Answer", Icons.article_outlined, maxLines: 2),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_noteTitleController.text.isNotEmpty && _noteContentController.text.isNotEmpty) {
                        setState(() {
                          _notes.add(TrainingNote(title: _noteTitleController.text, content: _noteContentController.text));
                          _noteTitleController.clear(); _noteContentController.clear();
                        });
                      }
                    },
                    child: const Text("ADD NOTE"),
                  ),
                ),
              ]),
              _buildNoteList(),

              const SizedBox(height: 32),
              _buildSubHeader("Step 3: Quiz Designer"),
              _buildQuizForm(),
              _buildQuizList(),

              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () async {
                  if (_selectedBrandId == null || _moduleTitleController.text.isEmpty) return;
                  final module = TrainingModuleModel(
                    id: _editingModuleId ?? "", 
                    brandId: _selectedBrandId!,
                    title: _moduleTitleController.text,
                    duration: _moduleDurationController.text,
                    description: _moduleDescriptionController.text,
                    demoVideoUrl: _demoVideoUrlController.text,
                    reelVideoUrls: List.from(_reelUrls),
                    notes: List.from(_notes),
                    questions: List.from(_questions),
                    progressPercent: 0.0,
                  );
                  if (_editingModuleId != null) await db.updateTrainingModule(module);
                  else await db.addTrainingModule(module);
                  _clearModuleForm();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success!")));
                },
                child: Text(_editingModuleId != null ? "UPDATE MODULE" : "PUBLISH TRAINING MODULE"),
              ),
            ]),

            const SizedBox(height: 60),
            _buildSectionHeader("Existing Modules", Icons.list_alt),
            _buildCard([
              StreamBuilder<List<TrainingModuleModel>>(
                stream: db.streamTrainingModules(null),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  final modules = snapshot.data ?? [];
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: modules.length,
                    itemBuilder: (context, index) {
                      final m = modules[index];
                      return ListTile(
                        title: Text(m.title),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editModule(m)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => db.deleteTrainingModule(m.id)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildReelList() {
    return Column(
      children: _reelUrls.map((url) => ListTile(
        title: Text(url, maxLines: 1),
        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _reelUrls.remove(url))),
      )).toList(),
    );
  }

  Widget _buildNoteList() {
    return Column(
      children: _notes.map((n) => ListTile(
        title: Text(n.title),
        subtitle: Text(n.content),
        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _notes.remove(n))),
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
                Radio<int>(
                  value: i, 
                  groupValue: _correctOptionIndex, 
                  onChanged: (v) => setState(() => _correctOptionIndex = v!),
                ),
                Expanded(child: _buildTextField(_optionControllers[i], "Option ${i + 1}", Icons.radio_button_off)),
              ],
            ),
          )),
          const SizedBox(height: 12),
          ElevatedButton.icon(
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
            label: const Text("ADD TO QUIZ"),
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
  const _ManageCampaigns({super.key});
  @override
  State<_ManageCampaigns> createState() => _ManageCampaignsState();
}

class _ManageCampaignsState extends State<_ManageCampaigns> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _imageUrlController = TextEditingController();
  
  String? _editingCampaignId;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  String? _selectedBrandId;
  String? _selectedBrandName;

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) _startDate = picked;
        else _endDate = picked;
      });
    }
  }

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
            const SizedBox(height: 20),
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
              _buildTextField(_imageUrlController, "Image URL", Icons.image),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text("Start Date", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      subtitle: Text("${_startDate.day}.${_startDate.month}.${_startDate.year}"),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () => _selectDate(context, true),
                      tileColor: const Color(0xFFF8F9FA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ListTile(
                      title: const Text("End Date (Expiry)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      subtitle: Text("${_endDate.day}.${_endDate.month}.${_endDate.year}"),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () => _selectDate(context, false),
                      tileColor: const Color(0xFFF8F9FA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_descController, "Short Description", Icons.description, maxLines: 2),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_selectedBrandId == null && _editingCampaignId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select a brand first!")));
                    return;
                  }
                  if (_titleController.text.isEmpty) return;

                  final campaign = Campaign(
                    id: _editingCampaignId ?? "",
                    campaignId: _editingCampaignId != null ? "existing" : "camp_${DateTime.now().millisecondsSinceEpoch}",
                    title: _titleController.text,
                    brandName: _selectedBrandName ?? "Generic",
                    payoutPerVisit: 0,
                    description: _descController.text,
                    status: "active",
                    imageUrl: _imageUrlController.text,
                    createdOn: DateTime.now(),
                    startDate: _startDate,
                    endDate: _endDate,
                    taskCount: 5,
                    creditsPerTask: 50,
                  );

                  if (_editingCampaignId != null) {
                    await db.updateCampaign(campaign);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Campaign Updated!")));
                  } else {
                    await db.addCampaign(campaign);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Campaign Published!")));
                  }

                  setState(() {
                    _editingCampaignId = null;
                    _titleController.clear();
                    _descController.clear();
                    _imageUrlController.clear();
                  });
                },
                child: Text(_editingCampaignId != null ? "UPDATE CAMPAIGN" : "PUBLISH CAMPAIGN"),
              ),
            ]),
            const SizedBox(height: 60),
            _buildSectionHeader("Existing Campaigns", Icons.list_alt),
            _buildCard([
              StreamBuilder<List<Campaign>>(
                stream: db.streamCampaigns(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
                  final campaigns = snapshot.data ?? [];
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: campaigns.length,
                    itemBuilder: (context, index) {
                      final c = campaigns[index];
                      return ListTile(
                        title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${c.brandName} • Expiry: ${c.endDate.day}.${c.endDate.month}.${c.endDate.year}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                setState(() {
                                  _editingCampaignId = c.id;
                                  _titleController.text = c.title;
                                  _imageUrlController.text = c.imageUrl;
                                  _descController.text = c.description;
                                  _startDate = c.startDate;
                                  _endDate = c.endDate;
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("Delete Campaign?"),
                                    content: const Text("This will remove the campaign."),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await db.deleteCampaign(c.id);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ManageTasks extends StatefulWidget {
  const _ManageTasks({super.key});
  @override
  State<_ManageTasks> createState() => _ManageTasksState();
}

class _ManageTasksState extends State<_ManageTasks> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _creditsController = TextEditingController(text: "50");
  final _radiusController = TextEditingController(text: "3.0");
  final _stepController = TextEditingController();
  
  final List<String> _steps = [];
  String? _selectedCampaignId;
  String? _editingTaskId;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _imageUrlController.dispose();
    _creditsController.dispose();
    _radiusController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) _startDate = picked;
        else _endDate = picked;
      });
    }
  }

  void _editTask(TaskModel task) {
    setState(() {
      _editingTaskId = task.id;
      _selectedCampaignId = task.campaignId;
      _titleController.text = task.title;
      _descController.text = task.description;
      _imageUrlController.text = task.imageUrl;
      _creditsController.text = task.credits.toString();
      _radiusController.text = task.locationRadius.toString();
      _startDate = task.startDate;
      _endDate = task.endDate;
      _steps.clear();
      _steps.addAll(task.steps);
    });
  }

  void _clearForm() {
    setState(() {
      _editingTaskId = null;
      _titleController.clear();
      _descController.clear();
      _imageUrlController.clear();
      _creditsController.text = "50";
      _radiusController.text = "3.0";
      _steps.clear();
      _selectedCampaignId = null;
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Task Manager", Icons.assignment),
            const SizedBox(height: 20),
            
            _buildCard([
              _buildSubHeader("Step 1: Link to Campaign"),
              StreamBuilder<List<Campaign>>(
                stream: db.streamCampaigns(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red));
                  if (snapshot.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
                  
                  final campaigns = snapshot.data ?? [];
                  if (campaigns.isEmpty) return const Text("No campaigns found. Please create one first!", style: TextStyle(color: Colors.orange));
                  
                  final isValidId = campaigns.any((c) => c.id == _selectedCampaignId);

                  return DropdownButtonFormField<String>(
                    value: isValidId ? _selectedCampaignId : null,
                    isExpanded: true,
                    decoration: _inputDecoration("Target Campaign", Icons.campaign),
                    items: campaigns.map((c) => DropdownMenuItem(value: c.id, child: Text(c.title))).toList(),
                    onChanged: (val) => setState(() => _selectedCampaignId = val),
                  );
                },
              ),
              const SizedBox(height: 24),

              _buildSubHeader("Step 2: Task Details"),
              _buildTextField(_titleController, "Task Title (e.g. Visit Shop & Demo)", Icons.title),
              const SizedBox(height: 16),
              _buildTextField(_imageUrlController, "Image URL", Icons.image),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_creditsController, "Credits / Reward", Icons.stars, keyboardType: TextInputType.number)),
                  const SizedBox(width: 20),
                  Expanded(child: _buildTextField(_radiusController, "Radius (km)", Icons.track_changes, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_descController, "Detailed Description", Icons.description, maxLines: 2),
              
              const SizedBox(height: 24),
              _buildSubHeader("Step 3: Timeline"),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text("Start Date", style: TextStyle(fontSize: 12)),
                      subtitle: Text("${_startDate.day}/${_startDate.month}/${_startDate.year}"),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () => _selectDate(context, true),
                      tileColor: const Color(0xFFF8F9FA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ListTile(
                      title: const Text("Deadline", style: TextStyle(fontSize: 12)),
                      subtitle: Text("${_endDate.day}/${_endDate.month}/${_endDate.year}"),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () => _selectDate(context, false),
                      tileColor: const Color(0xFFF8F9FA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              _buildSubHeader("Step 4: Completion Steps"),
              Row(
                children: [
                  Expanded(child: _buildTextField(_stepController, "Add instruction step...", Icons.list)),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () { 
                      if(_stepController.text.isNotEmpty) {
                        setState(() { _steps.add(_stepController.text); _stepController.clear(); }); 
                      }
                    }, 
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF6A00), size: 36),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._steps.asMap().entries.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                child: ListTile(
                  leading: CircleAvatar(radius: 12, backgroundColor: const Color(0xFFFF6A00), child: Text("${e.key + 1}", style: const TextStyle(color: Colors.white, fontSize: 10))),
                  title: Text(e.value, style: const TextStyle(fontSize: 14)),
                  trailing: IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20), onPressed: () => setState(() => _steps.removeAt(e.key))),
                ),
              )),

              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () async {
                  if (_titleController.text.isEmpty || _selectedCampaignId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a Campaign and enter a Title!")));
                    return;
                  }
                  final task = TaskModel(
                    id: _editingTaskId ?? "",
                    title: _titleController.text,
                    description: _descController.text,
                    imageUrl: _imageUrlController.text,
                    credits: double.tryParse(_creditsController.text) ?? 50.0,
                    startDate: _startDate,
                    endDate: _endDate,
                    category: "Promotion",
                    campaignId: _selectedCampaignId,
                    steps: List.from(_steps),
                    requirements: ["Submit proof", "Follow guidelines"],
                    locationRadius: double.tryParse(_radiusController.text) ?? 3.0,
                  );
                  
                  try {
                    if (_editingTaskId != null) {
                      await db.updateTask(task);
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Task Updated!")));
                    } else {
                      await db.addTask(task);
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Task Published Live!")));
                    }
                    _clearForm();
                  } catch (e) {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error saving task: $e")));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(_editingTaskId != null ? "UPDATE TASK DETAILS" : "PUBLISH TASK NOW", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ]),

            const SizedBox(height: 60),
            _buildSectionHeader("Current Active Tasks", Icons.list_alt),
            const SizedBox(height: 20),
            StreamBuilder<List<TaskModel>>(
              stream: db.streamTasks(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Text("Error loading tasks: ${snapshot.error}");
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                
                final tasks = snapshot.data ?? [];
                if (tasks.isEmpty) return const Center(child: Text("No tasks created yet.", style: TextStyle(color: Colors.black38)));

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final t = tasks[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text("Reward: ${t.credits} Credits • Radius: ${t.locationRadius}km", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
                            Text("Deadline: ${t.endDate.day}/${t.endDate.month}/${t.endDate.year}", style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit_note, color: Colors.blue, size: 28), onPressed: () => _editTask(t)),
                            IconButton(
                              icon: const Icon(Icons.delete_sweep, color: Colors.red, size: 28),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("Delete Task?"),
                                    content: const Text("This will permanently remove this task from the agent's view."),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await db.deleteTask(t.id);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CampaignApprovals extends StatelessWidget {
  const _CampaignApprovals({super.key});
  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("Pending Reviews", Icons.verified_user),
          const SizedBox(height: 30),
          Expanded(
            child: StreamBuilder<List<Submission>>(
              stream: db.streamPendingSubmissions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final List<Submission> subs = snapshot.data ?? [];
                if (subs.isEmpty) return const Center(child: Text("No pending reviews", style: TextStyle(color: Colors.black38)));
                return ListView.builder(
                  itemCount: subs.length,
                  itemBuilder: (context, index) {
                    final Submission s = subs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: CircleAvatar(backgroundImage: NetworkImage(s.selfieUrl)),
                        title: Text(s.agentName),
                        subtitle: Text(s.shopName),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _showRejectDialog(context, db, s),
                              child: const Text("Reject", style: TextStyle(color: Colors.red)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => db.processSubmission(s.id, s.agentId, true, s.credits, taskId: s.taskId),
                              child: const Text("Approve"),
                            ),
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

  void _showRejectDialog(BuildContext context, DatabaseService db, Submission s) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reject Submission"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Reason for rejection..."),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              db.processSubmission(s.id, s.agentId, false, 0.0, taskId: s.taskId, reason: controller.text.trim());
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Confirm Reject", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// UI Helpers
Widget _buildSectionHeader(String title, IconData icon) {
  return Row(children: [Icon(icon, color: const Color(0xFF0F172A), size: 28), const SizedBox(width: 12), Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))]);
}

Widget _buildCard(List<Widget> children) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 8))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1, TextInputType? keyboardType}) {
  return TextField(controller: controller, maxLines: maxLines, keyboardType: keyboardType, decoration: _inputDecoration(label, icon));
}

InputDecoration _inputDecoration(String label, IconData icon) {
  return InputDecoration(labelText: label, prefixIcon: Icon(icon, color: Colors.black26), filled: true, fillColor: const Color(0xFFF8F9FA), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none));
}

Widget _buildSubHeader(String title) {
  return Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)));
}
