import 'package:ailocity/screens/training_screen.dart';
import 'package:ailocity/widgets/dotted_divider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../screens/training_detail_screen.dart';

class TrainingRequiredBottomSheet extends StatelessWidget {
  final String? trainingId;

  const TrainingRequiredBottomSheet({super.key, this.trainingId});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),
          
          // Graduation Cap Icon Badge
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFE0E7FF),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.school, color: Color(0xFF6366F1), size: 40),
            ),
          ),
          const SizedBox(height: 24),
          
          const Text(
            "Training Required",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),
          
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(fontSize: 16, color: Color(0xFF475569), height: 1.5),
              children: [
                TextSpan(text: "You haven't completed the training yet.\nTo proceed with this campaign, "),
                TextSpan(
                  text: "please complete the training first.",
                  style: TextStyle(color: Color(0xFFFF6A00), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: DottedDivider(),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF6A00),
                    side: const BorderSide(color: Color(0xFFFF6A00), width: 1.5),
                    minimumSize: const Size(0, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Not Now", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>TrainingScreen()));
                    if (trainingId != null) {
                      final db = Provider.of<DatabaseService>(context, listen: false);
                      final module = await db.getTrainingModuleById(trainingId!);
                      if (module != null && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (c) => TrainingDetailScreen(module: module)),
                        );
                        return;
                      }
                    }
                    // Fallback if no specific module ID or module not found
                    // Navigation will naturally stay or can be directed to general training tab
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF008744),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 45),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Start Training", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
