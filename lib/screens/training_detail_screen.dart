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

class TrainingDetailScreen extends StatefulWidget {
  final TrainingModuleModel module;
  const TrainingDetailScreen({super.key, required this.module});

  @override
  State<TrainingDetailScreen> createState() => _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends State<TrainingDetailScreen> with SingleTickerProviderStateMixin {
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
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              const Text(
                "You have successfully cleared the quiz and completed this training module.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black38, fontSize: 14),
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
                  backgroundColor: const Color(0xFFF97316),
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("DOWNLOAD CERTIFICATE"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Go Back", style: TextStyle(color: Colors.black38)),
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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Training Details", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildHeader(module, progressText),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFFF97316),
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black38,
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
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHeader(TrainingModuleModel module, String progressText) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(8)),
            child: Text(module.brandId.substring(0, 5).toUpperCase(), style: const TextStyle(color: Color(0xFFF97316), fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          Text(module.title, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Master the core principles of professional field auditing.", style: TextStyle(color: Colors.black38, fontSize: 14)),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildMetaInfo(Icons.timer_outlined, module.duration),
              const SizedBox(width: 16),
              _buildMetaInfo(Icons.bar_chart, "Intermediate"),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Course Progress", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              Text(progressText, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF22C55E))),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: module.progressPercent,
            backgroundColor: Colors.grey.shade100,
            color: const Color(0xFF22C55E),
            borderRadius: BorderRadius.circular(10),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade400, size: 16),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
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
          const Text("About Module", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          Text(
            module.description.isNotEmpty ? module.description : "No overview available for this module.",
            style: const TextStyle(color: Colors.black54, fontSize: 15, height: 1.6),
          ),

          if (reelUrls.isNotEmpty) ...[
            const SizedBox(height: 32),
            const Text("Key Concept Reels", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 16),
            SizedBox(
              height: 340,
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
        ? _buildEmptyState("No notes available", Icons.note_alt_outlined)
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, color: Color(0xFFF97316), size: 20),
                    const SizedBox(width: 14),
                    Expanded(child: Text(notes[index], style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.4))),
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

    final question = questions[0];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Question 1 of 1", style: TextStyle(color: Colors.black38, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(question.questionText, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...List.generate(question.options.length, (i) {
            final selectedOption = trainingController.getSelectedOption(0);
            bool isSelected = selectedOption == i;
            
            return GestureDetector(
              onTap: _quizSubmitted ? null : () => trainingController.selectOption(0, i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFF97316) : Colors.grey.shade200,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? const Color(0xFFF97316) : Colors.grey.shade300),
                    const SizedBox(width: 16),
                    Expanded(child: Text(question.options[i], style: TextStyle(color: isSelected ? const Color(0xFF0F172A) : Colors.black54, fontSize: 15, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 32),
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
              backgroundColor: const Color(0xFFF97316),
              disabledBackgroundColor: Colors.grey.shade200,
            ),
            child: trainingController.isSubmitting 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(_quizSubmitted ? (trainingController.lastQuizScore >= 80 ? "COMPLETED" : "RETRY QUIZ") : "SUBMIT ANSWERS"),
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
          Icon(icon, size: 64, color: Colors.black12),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(color: Colors.black26, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text("WATCH VIDEO LESSON", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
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
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: Chewie(controller: _chewieController!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white24)),
            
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
                borderRadius: BorderRadius.circular(20),
                child: Center(
                  child: AnimatedOpacity(
                    opacity: _videoPlayerController.value.isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 64),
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
