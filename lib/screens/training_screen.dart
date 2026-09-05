import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/training_model.dart';
import 'brand_modules_screen.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);



    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Training",
          style: TextStyle(fontSize:18,color: Color(0xFF0F172A), fontWeight: FontWeight.bold,fontFamily: "Manrope"),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
      ),

      body: StreamBuilder<List<BrandModel>>(
        stream: dbService.streamBrands(),
        builder: (context, brandSnapshot) {
          if (brandSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00)));
          }
          final brands = brandSnapshot.data ?? [];
          
          if (brands.isEmpty) {
            return _buildEmptyState();
          }

          return StreamBuilder<List<TrainingModuleModel>>(
            stream: dbService.streamTrainingModules(null),
            builder: (context, moduleSnapshot) {
              final allModules = moduleSnapshot.data ?? [];
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                physics: const BouncingScrollPhysics(),
                itemCount: brands.length,
                itemBuilder: (context, index) {
                  final brand = brands[index];
                  final moduleCount = allModules.where((m) => m.brandId == brand.id).length;
                  
                  return _buildBrandCard(context, brand, moduleCount, index);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBrandCard(BuildContext context, BrandModel brand, int moduleCount,int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _getModuleBgColor(index),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.05)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BrandModulesScreen(
                  brandId: brand.id,
                  brandName: brand.name,
                  brandLogoUrl: brand.logoUrl,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                // Brand Logo
                Container(
                  width: 80,
                  height: 80,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)
                    ],
                  ),
                  child: Image.network(
                    brand.logoUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(Icons.business, color: Colors.orange, size: 30),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        brand.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        brand.category.isNotEmpty ? brand.category : "Master your skills...",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Colors.black45),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getModuleColor(index),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              "${moduleCount.toString().padLeft(2, '0')} Trainings",
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            "No brands available",
            style: TextStyle(color: Color(0xFF1A1A1A), fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Color _getModuleColor(int i) {
    List<Color> colors = [Colors.blue, Colors.orange, Colors.green, Colors.purple];
    return colors[i % colors.length];
  }

  Color _getModuleBgColor(int i) {
    return _getModuleColor(i).withValues(alpha: 0.08);
  }
}
