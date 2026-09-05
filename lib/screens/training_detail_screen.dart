import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:lottie/lottie.dart';
import '../models/training_model.dart';
import '../controllers/training_controller.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'certificate_screen.dart';
import 'short_reel_screen.dart';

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
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
    final authService = Provider.of<AuthService>(context, listen: false);
    final db = Provider.of<DatabaseService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null) return const Scaffold(body: Center(child: Text("Please Login")));

    return StreamBuilder<Map<String, double>>(
      stream: db.streamUserProgress(user.uid),
      builder: (context, snapshot) {
        final progressMap = snapshot.data ?? {};
        final currentProgress = progressMap[widget.module.id] ?? widget.module.progressPercent;
        final progressText = "${(currentProgress * 100).toInt()}% Completed";

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  backgroundColor: const Color(0xFFF8FAFC),
                  elevation: 0,
                  pinned: true,
                  leading:  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0F172A).withValues(alpha: 0.1))),
                      child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF0F172A), size: 14),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(widget.module.title, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold,fontFamily: 'Manrope',fontSize: 18)
                  ),
                  centerTitle: false,
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    // 1. Top Video/Reel Section (Scrollable Header) - Only visible in Overview tab
                    if (widget.module.demoVideoUrl.isNotEmpty && _tabController.index == 0)
                      _TopVideoPlayer(url: widget.module.demoVideoUrl),

                    // 2. Progress Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE4EBEF)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Your Progress", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1E293B),fontFamily: 'Manrope')),
                                Text(progressText, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF22C55E),fontFamily: 'Manrope')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: currentProgress,
                                backgroundColor: const Color(0xFFE2E8F0),
                                color: const Color(0xFF22C55E),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 3. Tab Bar
                    Container(
                      height: 35,
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(12),topRight: Radius.circular(12)),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFFF97316),
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(12),topRight: Radius.circular(12)),
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.black45,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13,fontFamily: 'Manrope'),
                        tabs: const [
                          Tab(text: "Overview"),
                          Tab(text: "Notes"),
                          Tab(text: "Quiz"),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFFE4EBEF), thickness: 1,height: 0,),
                    SizedBox(height: 10,),
                  ]),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(widget.module),
                _buildNotesTab(widget.module),
                _buildQuizTab(widget.module),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomBar(currentProgress),
        );
      },
    );
  }

  Widget _buildBottomBar(double currentProgress) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final db = Provider.of<DatabaseService>(context, listen: false);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () async {
            final user = authService.currentUser;
            if (user == null) return;
            
            if (_tabController.index < 2) {
              // Mark current step as complete (e.g. 33% per tab)
              double newProgress = (_tabController.index + 1) * 0.33;
              if (newProgress > currentProgress) {
                await db.updateUserTrainingProgress(user.uid, widget.module.id, newProgress, false);
              }
              _tabController.animateTo(_tabController.index + 1);
              setState(() {}); 
            } else {
              // Quiz Tab
              final trainingController = Provider.of<TrainingController>(context, listen: false);
              if (!_quizSubmitted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please complete the quiz first!")));
              } else if (trainingController.lastQuizScore < 80) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("You need at least 80% to complete!")));
              } else {
                Navigator.pop(context);
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF97316),
            foregroundColor: Colors.white,
            minimumSize: const Size(10, 45),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            _tabController.index == 2 
              ? (_quizSubmitted ? "Finish Training" : "Submit Quiz First") 
              : "Mark As Completed", 
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600,fontFamily: 'Manrope')
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(TrainingModuleModel module) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Text(
              module.description.isNotEmpty ? module.description : "No description available.",
              style: const TextStyle(color: Colors.black54, fontSize: 15, height: 1.6),
            ),
          ),
          
          if (module.reelVideoUrls.length > 1) ...[
            const SizedBox(height: 16),
            const Text("Key Concept Reels", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 16),
            SizedBox(
              height: 220, // Responsive height for reels
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: module.reelVideoUrls.length - 1,
                itemBuilder: (c, i) => GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ShortReelScreen(
                          videoUrls: module.reelVideoUrls.sublist(1),
                          initialIndex: i,
                        ),
                      ),
                    );
                  },
                  child: _ReelVideoCard(url: module.reelVideoUrls[i+1]),
                ),
              ),
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildNotesTab(TrainingModuleModel module) {
    if (module.notes.isEmpty) return _buildEmptyState("No notes available", Icons.note_outlined);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemCount: module.notes.length,
      itemBuilder: (context, index) {
        final note = module.notes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade100,width: 2),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: Text(
              "${(index + 1).toString().padLeft(2, '0')}:",
              style: const TextStyle(fontSize: 16,fontWeight: FontWeight.w600, color: Color(0xFF0F172A),fontFamily: 'Manrope'),
            ),
            title: Text(
              note.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0F172A),fontFamily: 'Manrope'),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFE4EBEF), width: 1)
                  ),
                  child: Text(
                    note.content,
                    style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.5),
                  ),
                ),
              ),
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

    final currentIndex = trainingController.currentQuestionIndex;
    final question = questions[currentIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      physics: const BouncingScrollPhysics(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Question", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                Text("${currentIndex + 1}/${questions.length}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (currentIndex + 1) / questions.length,
              backgroundColor: Colors.grey.shade100,
              color: Colors.orange,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 18),
            Text(
              "${String.fromCharCode(65 + currentIndex)}. ${question.questionText}",
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(question.options.length, (i) {
              final selectedOption = trainingController.getSelectedOption(currentIndex);
              bool isSelected = selectedOption == i;
              
              return GestureDetector(
                onTap: _quizSubmitted ? null : () => trainingController.selectOption(currentIndex, i),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFF97316) : Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 25,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: isSelected ? const Color(0xFFF97316) : Colors.grey.shade200),
                        ),
                        child: Center(child: Text(String.fromCharCode(65 + i), style: const TextStyle(fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Text(question.options[i], style: const TextStyle(color: Colors.black54, fontSize: 14))),
                      if (isSelected)
                        const Icon(Icons.radio_button_checked, color: Color(0xFFF97316), size: 20),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: currentIndex == 0 ? null : () => trainingController.previousQuestion(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: const BorderSide(color: Colors.orange),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chevron_left, size: 18),
                            SizedBox(width: 4),
                            Text("Previous", style: TextStyle(fontWeight: FontWeight.w600,fontFamily: 'Manrope')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (trainingController.getSelectedOption(currentIndex) == null || _quizSubmitted || trainingController.isSubmitting)
                            ? null
                            : () async {
                                if (currentIndex < questions.length - 1) {
                                  trainingController.nextQuestion(questions.length);
                                } else {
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
                                      _showSuccessDialog(CertificateModel(
                                        certificateId: certId,
                                        userId: user.uid,
                                        userName: user.displayName ?? "Agent",
                                        moduleName: module.title,
                                        brandName: _brand?.name ?? "Partner Brand",
                                        completedDate: "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                                        brandLogoUrl: _brand?.logoUrl ?? "",
                                      ));
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Quiz Failed. Score: ${trainingController.lastQuizScore.toInt()}%"), backgroundColor: Colors.redAccent),
                                      );
                                    }
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              currentIndex < questions.length - 1 ? "Next Question" : "Submit Quiz",
                              style: const TextStyle(fontWeight: FontWeight.w600,fontSize: 14,fontFamily: 'Manrope'),
                            ),
                            const SizedBox(width: 4),
                            Icon(currentIndex < questions.length - 1 ? Icons.chevron_right : Icons.check_circle, size: 17),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
            ),
          ],
        ),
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
}

class _TopVideoPlayer extends StatefulWidget {
  final String url;
  const _TopVideoPlayer({required this.url});

  @override
  State<_TopVideoPlayer> createState() => _TopVideoPlayerState();
}

class _TopVideoPlayerState extends State<_TopVideoPlayer> {
  late VideoPlayerController _controller;
  ChewieController? _chewieController;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final uri = Uri.parse(widget.url);
      if (!uri.hasScheme || 
          (!widget.url.endsWith(".mp4") && 
           !widget.url.contains("firebasestorage") &&
           !widget.url.contains("drive.google.com"))) {
        debugPrint("Warning: URL might not be a direct streamable video: ${widget.url}");
      }
      
      _controller = VideoPlayerController.networkUrl(uri);
      
      // Add a timeout to initialization to prevent infinite loading
      await _controller.initialize().timeout(const Duration(seconds: 15));
      
      _chewieController = ChewieController(
        videoPlayerController: _controller,
        aspectRatio: _controller.value.aspectRatio,
        autoPlay: false,
        looping: false,
        errorBuilder: (context, errorMessage) => _buildErrorUI(errorMessage),
      );
    } catch (e) {
      debugPrint("Video Initialize Error: $e");
      if (mounted) setState(() => _hasError = true);
    }
    if (mounted) setState(() {});
  }

  Widget _buildErrorUI([String? msg]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          Text(
            msg?.contains("403") == true ? "Permission Denied (CORS?)" : "Video Failed to Load",
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          const Text("Ensure direct link is used", style: TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic Aspect Ratio based on video metadata
    final double aspectRatio = (_chewieController != null && _controller.value.isInitialized)
        ? _controller.value.aspectRatio
        : 16 / 9;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        color: Colors.black,
        child: _hasError
            ? _buildErrorUI()
            : (_chewieController != null && _controller.value.isInitialized)
                ? Chewie(controller: _chewieController!)
                : const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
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
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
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
                borderRadius: BorderRadius.circular(16),
                child: Center(
                  child: AnimatedOpacity(
                    opacity: _videoPlayerController.value.isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 48),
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
