import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/training_model.dart';
import '../services/auth_service.dart';
import 'training_detail_screen.dart';

class BrandModulesScreen extends StatelessWidget {
  final String brandId;
  final String brandName;
  final String brandLogoUrl;

  const BrandModulesScreen({
    super.key,
    required this.brandId,
    required this.brandName,
    required this.brandLogoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading:IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0F172A).withValues(alpha: 0.1))),
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF0F172A), size: 14),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          brandName,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold,fontFamily: 'Manrope',fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: user == null 
        ? const Center(child: Text("Please login to see progress"))
        : StreamBuilder<Map<String, double>>(
            stream: dbService.streamUserProgress(user.uid),
            builder: (context, progressSnapshot) {
              final userProgress = progressSnapshot.data ?? {};

              return StreamBuilder<List<TrainingModuleModel>>(
                stream: dbService.streamTrainingModules(brandId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B00)));
                  }
                  final baseModules = snapshot.data ?? [];
                  if (baseModules.isEmpty) {
                    return _buildEmptyState();
                  }

                  // Merge User Progress into Modules
                  final modules = baseModules.map((m) {
                    final progress = userProgress[m.id] ?? 0.0;
                    return m.copyWith(progressPercent: progress);
                  }).toList();

                  // Calculate Overall Progress
                  double totalProgress = 0;
                  if (modules.isNotEmpty) {
                    for (var m in modules) {
                      totalProgress += m.progressPercent;
                    }
                    totalProgress = totalProgress / modules.length;
                  }

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Overall Progress Header
                        _buildProgressHeader(brandName, modules.length, totalProgress, brandLogoUrl),
                        
                        const SizedBox(height: 15),
                        
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            "All Trainings",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A),fontFamily: 'Manrope'),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: modules.length,
                          itemBuilder: (context, index) {
                            return _buildModuleCard(context, modules[index], index + 1);
                          },
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  );
                },
              );
            }
          ),
    );
  }

  Widget _buildProgressHeader(String brandName, int count, double progress, String logoUrl) {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color:  Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Small Brand Icon
              Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                  boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.3), blurRadius: 4)],
                ),
                child: Image.network(
                  logoUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const Icon(Icons.school, color: Colors.blue, size: 30),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$brandName Trainings",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Complete all trainings to become ready ...",
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${count.toString().padLeft(2, '0')} Trainings",
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Overall Progress", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1E293B))),
              Text(
                "${(progress * 100).toInt()}% Completed",
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF6366F1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFE2E8F0),
              color: const Color(0xFF6366F1),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(BuildContext context, TrainingModuleModel module, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TrainingDetailScreen(module: module)),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Module ID box
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getModuleBgColor(index),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_getModuleIcon(index), color: _getModuleColor(index), size: 20),
                      Text(
                        index.toString().padLeft(2, '0'),
                        style: TextStyle(color: _getModuleColor(index), fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Introduction Of $brandName", 
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: Colors.grey.shade400),
                            const SizedBox(width: 4),
                            Text(module.duration, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                            const SizedBox(width: 10),
                            Icon(Icons.bar_chart, size: 12, color: const Color(0xFF6366F1).withValues(alpha: 0.5)),
                            const SizedBox(width: 4),
                            Text(
                              "${(module.progressPercent * 100).toInt()}% Completed",
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6366F1)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFF6A00).withValues(alpha: 0.3)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6A00),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Color(0x4DFF6A00), blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    child: const Icon(Icons.arrow_forward_outlined, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getModuleColor(int i) {
    List<Color> colors = [Colors.blue, Colors.orange, Colors.green, Colors.purple];
    return colors[i % colors.length];
  }

  Color _getModuleBgColor(int i) {
    return _getModuleColor(i).withOpacity(0.08);
  }

  IconData _getModuleIcon(int i) {
    List<IconData> icons = [Icons.book_outlined, Icons.settings_outlined, Icons.track_changes_outlined];
    return icons[i % icons.length];
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "No modules found",
            style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
