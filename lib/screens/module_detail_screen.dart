import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:lottie/lottie.dart';
import '../models/training_model.dart';
import '../controllers/training_controller.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'certificate_screen.dart';

class ModuleDetailScreen extends StatefulWidget {
  final TrainingModuleModel module;
  const ModuleDetailScreen({super.key, required this.module});

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _quizSubmitted = false;
  BrandModel? _brand;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBrand();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TrainingController>(context, listen: false).resetQuiz();
    });
  }

  Future<void> _loadBrand() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final brand = await db.getBrandById(widget.module.brandId);
    if (mounted) setState(() => _brand = brand);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showSuccessDialog(CertificateModel certificate) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.network(
                'https://assets10.lottiefiles.com/packages/lf20_vz9m98er.json',
                height: 180,
                repeat: false,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.check_circle, color: Colors.green, size: 80),
              ),
              const Text(
                "Congratulations!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              const Text(
                "You have successfully cleared the quiz and completed this training module.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CertificateScreen(certificate: certificate)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6A00),
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("DOWNLOAD CERTIFICATE"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Go Back", style: TextStyle(color: Colors.white38)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final progressText = "${(module.progressPercent * 100).toInt()}% Completed";

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Module Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildHeader(module, progressText),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFFFF6A00),
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white38,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [
                Tab(text: "Overview"),
                Tab(text: "Notes"),
                Tab(text: "Quiz"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(module),
                _buildNotesTab(module),
                _buildQuizTab(module),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(TrainingModuleModel module, String progressText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            module.title,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Learning Progress", style: TextStyle(fontSize: 14, color: Colors.white60)),
              Text(progressText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFFF6A00))),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: module.progressPercent,
              backgroundColor: const Color(0xFF1E293B),
              color: const Color(0xFFFF6A00),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(TrainingModuleModel module) {
    final reelUrls = module.reelVideoUrls;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          Text(
            module.description.isNotEmpty ? module.description : "Master the essential skills for field auditing through this comprehensive training guide.",
            style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6),
          ),

          if (reelUrls.isNotEmpty) ...[
            const SizedBox(height: 32),
            const Text("Short Video Reels", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            SizedBox(
              height: 360,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: reelUrls.length,
                itemBuilder: (context, index) {
                  return _ReelVideoCard(url: reelUrls[index]);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesTab(TrainingModuleModel module) {
    final notes = module.notes;
    return notes.isEmpty
        ? _buildEmptyState("No training notes available", Icons.note_alt_outlined)
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.stars_rounded, color: Color(0xFFFF6A00), size: 24),
                    const SizedBox(width: 16),
                    Expanded(child: Text(notes[index] as String, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5))),
                  ],
                ),
              );
            },
          );
  }

  Widget _buildQuizTab(TrainingModuleModel module) {
    final trainingController = Provider.of<TrainingController>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final questions = module.questions;
    
    if (questions.isEmpty) return _buildEmptyState("No quiz available", Icons.quiz_outlined);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Module Knowledge Check", style: TextStyle(color: const Color(0xFFFF6A00), fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(questions[0].questionText, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          ...List.generate(questions[0].options.length, (i) {
            final selectedOption = trainingController.getSelectedOption(0);
            bool isSelected = selectedOption == i;
            
            return GestureDetector(
              onTap: _quizSubmitted ? null : () => trainingController.selectOption(0, i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF6A00).withOpacity(0.1) : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFFF6A00) : Colors.white10,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? const Color(0xFFFF6A00) : Colors.white24),
                    const SizedBox(width: 16),
                    Expanded(child: Text(questions[0].options[i], style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: (trainingController.getSelectedOption(0) == null || _quizSubmitted || trainingController.isSubmitting || _brand == null) 
                ? null 
                : () async {
                    final user = authService.currentUser;
                    if (user == null) return;

                    final success = await trainingController.submitQuiz(
                      userId: user.uid,
                      userName: user.displayName ?? "Agent",
                      brandName: _brand?.name ?? "Partner Brand",
                      brandLogoUrl: _brand?.logoUrl ?? "",
                      module: module,
                    );

                    if (mounted) {
                      setState(() => _quizSubmitted = true);
                      if (success) {
                        final certId = "CERT_${user.uid.substring(0, 5)}_${module.id}";
                        final now = DateTime.now();
                        _showSuccessDialog(CertificateModel(
                          certificateId: certId,
                          userId: user.uid,
                          userName: user.displayName ?? "Agent",
                          moduleName: module.title,
                          brandName: _brand?.name ?? "Partner Brand",
                          completedDate: "${now.day}/${now.month}/${now.year}",
                          brandLogoUrl: _brand?.logoUrl ?? "",
                        ));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Quiz Failed. Score: ${trainingController.lastQuizScore.toInt()}%"), backgroundColor: Colors.redAccent),
                        );
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6A00),
              minimumSize: const Size(double.infinity, 64),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              disabledBackgroundColor: Colors.white10,
            ),
            child: trainingController.isSubmitting 
              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(_quizSubmitted ? (trainingController.lastQuizScore >= 80 ? "SUBMITTED" : "RETRY QUIZ") : "SUBMIT QUIZ", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(color: Colors.white38, fontSize: 16)),
        ],
      ),
    );
  }
}

class _ReelVideoCard extends StatefulWidget {
  final String url;
  const _ReelVideoCard({required this.url});

  @override
  State<_ReelVideoCard> createState() => _ReelVideoCardState();
}

class _ReelVideoCardState extends State<_ReelVideoCard> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await _videoPlayerController.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      aspectRatio: 9 / 16,
      autoPlay: false,
      looping: true,
      showControls: false,
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Chewie(controller: _chewieController!),
            )
          else
            const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
            
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    if (_videoPlayerController.value.isPlaying) {
                      _videoPlayerController.pause();
                    } else {
                      _videoPlayerController.play();
                    }
                  });
                },
                borderRadius: BorderRadius.circular(24),
                child: Center(
                  child: AnimatedOpacity(
                    opacity: _videoPlayerController.value.isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 64),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
