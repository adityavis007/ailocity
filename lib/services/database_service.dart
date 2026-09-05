import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import '../models/user_profile.dart';
import '../models/campaign.dart';
import '../models/submission.dart';
import '../models/training_model.dart';
import '../models/task_model.dart';
import '../models/enums.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  // File Upload Methods
  Future<String> uploadFile(String path, Uint8List fileBytes, String fileName) async {
    try {
      final ref = _storage.ref().child(path).child(fileName);
      final uploadTask = await ref.putData(fileBytes);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception("File Upload Failed: $e");
    }
  }

  // User Methods
  Future<void> saveUserProfile(UserProfile profile) async {
    await _db.collection('users').doc(profile.uid).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserProfile.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<UserProfile?> streamUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return UserProfile.fromMap(snapshot.data()!);
      }
      return null;
    });
  }

  // Campaign Methods
  Stream<List<Campaign>> streamCampaigns() {
    return _db.collection('campaigns').snapshots().handleError((error) {
      debugPrint("FIRESTORE ERROR [streamCampaigns]: $error");
      if (error.toString().contains("FAILED_PRECONDITION")) {
        debugPrint("CRITICAL: Missing Firestore Index! Check the link in the console above.");
      }
    }).map((snapshot) {
      debugPrint("FIRESTORE SUCCESS: Fetched ${snapshot.docs.length} campaigns");
      return snapshot.docs.map((doc) => Campaign.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Submission Methods
  Future<void> submitAudit(Submission submission) async {
    await _db.collection('submissions').add(submission.toMap());
  }

  Stream<List<Submission>> streamAgentSubmissions(String agentId) {
    return _db
        .collection('submissions')
        .where('agent_id', isEqualTo: agentId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Submission.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Training Methods
  Stream<List<BrandModel>> streamBrands() {
    return _db.collection('brands').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => BrandModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<BrandModel?> getBrandById(String brandId) async {
    final doc = await _db.collection('brands').doc(brandId).get();
    if (doc.exists && doc.data() != null) {
      return BrandModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Stream<List<TrainingModuleModel>> streamTrainingModules(String? brandId) {
    Query query = _db.collection('training_modules');
    if (brandId != null) {
      query = query.where('brandId', isEqualTo: brandId);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TrainingModuleModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
    });
  }

  Future<TrainingModuleModel?> getTrainingModuleById(String moduleId) async {
    final doc = await _db.collection('training_modules').doc(moduleId).get();
    if (doc.exists && doc.data() != null) {
      return TrainingModuleModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<void> updateUserTrainingProgress(String userId, String moduleId, double progress, bool isCompleted) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('trainings')
        .doc(moduleId)
        .set({
      'progress': progress,
      'isCompleted': isCompleted,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveCertificate(CertificateModel certificate) async {
    await _db.collection('certificates').doc(certificate.certificateId).set(certificate.toMap());
  }

  Stream<Map<String, double>> streamUserProgress(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('trainings')
        .snapshots()
        .map((snapshot) {
      final progressMap = <String, double>{};
      for (var doc in snapshot.docs) {
        progressMap[doc.id] = (doc.data()['progress'] as num?)?.toDouble() ?? 0.0;
      }
      return progressMap;
    });
  }

  Stream<Set<String>> streamCompletedTrainings(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('trainings')
        .where('isCompleted', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  // Admin Methods
  Future<void> addBrand(String name, String logoUrl, String category) async {
    await _db.collection('brands').add({
      'name': name,
      'logoUrl': logoUrl,
      'category': category,
    });
  }

  Future<void> updateBrand(String id, String name, String logoUrl, String category) async {
    await _db.collection('brands').doc(id).update({
      'name': name,
      'logoUrl': logoUrl,
      'category': category,
    });
  }

  Future<void> deleteBrand(String id) async {
    await _db.collection('brands').doc(id).delete();
  }

  Future<void> addTrainingModule(TrainingModuleModel module) async {
    await _db.collection('training_modules').add(module.toMap());
  }

  Future<void> updateTrainingModule(TrainingModuleModel module) async {
    await _db.collection('training_modules').doc(module.id).update(module.toMap());
  }

  Future<void> deleteTrainingModule(String moduleId) async {
    await _db.collection('training_modules').doc(moduleId).delete();
  }

  Future<void> addCampaign(Campaign campaign) async {
    await _db.collection('campaigns').add(campaign.toMap());
  }

  Future<void> updateCampaign(Campaign campaign) async {
    await _db.collection('campaigns').doc(campaign.id).update(campaign.toMap());
  }

  Future<void> deleteCampaign(String id) async {
    await _db.collection('campaigns').doc(id).delete();
  }

  Future<void> registerForCampaign(String campaignId, String userId) async {
    await _db.collection('campaigns').doc(campaignId).update({
      'registeredUsers': FieldValue.arrayUnion([userId])
    });
  }

  Stream<List<Submission>> streamPendingSubmissions() {
    return _db
        .collection('submissions')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Submission.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> processSubmission(String submissionId, String agentId, bool isApproved, double amount, {String? taskId, String? reason}) async {
    final status = isApproved ? 'approved' : 'rejected';
    
    WriteBatch batch = _db.batch();
    
    // 1. Update Submission status
    batch.update(_db.collection('submissions').doc(submissionId), {
      'status': status,
      'rejectionReason': reason,
    });
    
    // 2. Update Task status and relevant timestamp if taskId is provided
    if (taskId != null) {
      final taskUpdates = <String, dynamic>{
        'status': isApproved ? TaskStatus.approved.name : TaskStatus.rejected.name,
      };
      if (isApproved) {
        taskUpdates['approvedAt'] = DateTime.now().toIso8601String();
      } else {
        taskUpdates['rejectedAt'] = DateTime.now().toIso8601String();
        taskUpdates['rejectionReason'] = reason;
      }
      batch.update(_db.collection('tasks').doc(taskId), taskUpdates);
    }
    
    if (isApproved) {
      // 3. Update User Wallet
      DocumentReference userRef = _db.collection('users').doc(agentId);
      batch.update(userRef, {
        'walletBalance': FieldValue.increment(amount),
        'totalEarned': FieldValue.increment(amount),
        'pendingCredits': FieldValue.increment(-amount),
      });

      // 4. Create Transaction Entry
      DocumentReference txRef = _db.collection('transactions').doc();
      batch.set(txRef, {
        'userId': agentId,
        'title': 'Campaign Reward',
        'amount': amount,
        'type': TransactionType.credit.name,
        'status': TransactionStatus.completed.name,
        'timestamp': FieldValue.serverTimestamp(),
        'relatedId': submissionId,
      });
    }
    
    await batch.commit();
  }

  // Transaction Methods
  Stream<List<TransactionModel>> streamUserTransactions(String userId) {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TransactionModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> requestWithdrawal(String userId, double amount) async {
    WriteBatch batch = _db.batch();
    
    // 1. Update User Wallet
    DocumentReference userRef = _db.collection('users').doc(userId);
    batch.update(userRef, {
      'walletBalance': FieldValue.increment(-amount),
    });

    // 2. Create Transaction Entry
    DocumentReference txRef = _db.collection('transactions').doc();
    batch.set(txRef, {
      'userId': userId,
      'title': 'Withdrawal to Bank',
      'amount': amount,
      'type': TransactionType.debit.name,
      'status': TransactionStatus.processed.name,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // Task Methods
  Stream<List<TaskModel>> streamTasks() {
    return _db.collection('tasks').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TaskModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addTask(TaskModel task) async {
    await _db.collection('tasks').add(task.toJson());
  }

  Future<void> updateTask(TaskModel task) async {
    await _db.collection('tasks').doc(task.id).update(task.toJson());
  }

  Future<void> deleteTask(String taskId) async {
    await _db.collection('tasks').doc(taskId).delete();
  }

  Future<void> acceptTask(String taskId, String agentId) async {
    await _db.collection('tasks').doc(taskId).update({
      'status': TaskStatus.accepted.name,
      'assignedAgentId': agentId,
      'acceptedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> completeTask(String taskId) async {
    await _db.collection('tasks').doc(taskId).update({
      'status': TaskStatus.submitted.name,
    });
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus status, {
    String? selfieUrl,
    double? lat,
    double? lng,
    String? intent,
    String? objection,
  }) async {
    final updates = <String, dynamic>{
      'status': status.name,
    };
    if (selfieUrl != null) updates['selfieUrl'] = selfieUrl;
    if (lat != null) updates['latitude'] = lat;
    if (lng != null) updates['longitude'] = lng;
    if (intent != null) updates['customerIntent'] = intent;
    if (objection != null) updates['objections'] = objection;
    if (status == TaskStatus.submitted) {
      updates['submittedAt'] = DateTime.now().toIso8601String();
    }

    await _db.collection('tasks').doc(taskId).update(updates);
  }

  Future<void> skipTask(String taskId) async {
     // Optional: Implement skip logic
  }

  // Seed Default Task
  Future<void> seedDefaultTask() async {
    final task = TaskModel(
      id: '',
      title: "Give A Product Demo",
      description: "Visit businesses, shop, or the potential customer and demonstrate the GlowCare Natural Serum.",
      imageUrl: "https://firebasestorage.googleapis.com/v0/b/assign-a7eb5.firebasestorage.app/o/assets%2Fdemo_task.png?alt=media",
      credits: 50.0,
      startDate: DateTime(2026, 9, 2, 14, 30),
      endDate: DateTime(2026, 9, 5, 14, 30),
      category: "Promotion",
      steps: [
        "Visit a suitable location/business",
        "Demonstrate the product",
        "Explain its key benefits",
        "Show the product to at least 10 people",
        "Submit the required proof after completing the task"
      ],
      locationRadius: 3.0,
      requirements: [
        "Follow all campaign guidelines",
        "Complete the task before the deadline",
        "Submit valid proof for verification"
      ],
    );
    await addTask(task);
  }

  Future<void> seedTrainingModules() async {
    // 1. Check or Create Brands
    final brandsSnapshot = await _db.collection('brands').get();
    String? parleGId;
    String? patanjaliId;

    for (var doc in brandsSnapshot.docs) {
      final name = doc.data()['name'] as String?;
      if (name == 'Parle-G') parleGId = doc.id;
      if (name == 'Patanjali') patanjaliId = doc.id;
    }

    if (parleGId == null) {
      final ref = await _db.collection('brands').add({
        'name': 'Parle-G',
        'logoUrl': 'https://firebasestorage.googleapis.com/v0/b/assign-a7eb5.firebasestorage.app/o/assets%2Fparleg_logo.png?alt=media',
        'category': 'FMCG',
      });
      parleGId = ref.id;
    }

    if (patanjaliId == null) {
      final ref = await _db.collection('brands').add({
        'name': 'Patanjali',
        'logoUrl': 'https://firebasestorage.googleapis.com/v0/b/assign-a7eb5.firebasestorage.app/o/assets%2Fpatanjali_logo.png?alt=media',
        'category': 'FMCG',
      });
      patanjaliId = ref.id;
    }

    // 2. Add Modules
    final parleGModule = TrainingModuleModel(
      id: '',
      brandId: parleGId,
      title: 'Parle-G Masterclass',
      duration: '15 mins',
      description: 'Comprehensive training on Parle-G sales and distribution.',
      demoVideoUrl: 'https://drive.google.com/uc?export=download&id=1ddmqGeP2jzzEmM9VI6Pu61h7CULROuBc',
      reelVideoUrls: ['https://drive.google.com/uc?export=download&id=1ddmqGeP2jzzEmM9VI6Pu61h7CULROuBc'],
      notes: [
        TrainingNote(title: 'Introduction', content: 'Parle-G is the world\'s largest selling biscuit brand.'),
        TrainingNote(title: 'Placement', content: 'Ensure Parle-G is at eye level in all stores.'),
      ],
      questions: [
        QuizQuestion(questionText: 'Which brand is the largest selling biscuit in the world?', options: ['Parle-G', 'Britannia', 'Oreo', 'Sunfeast'], correctIndex: 0),
      ],
    );

    final patanjaliModule = TrainingModuleModel(
      id: '',
      brandId: patanjaliId,
      title: 'Patanjali Ayurveda Training',
      duration: '12 mins',
      description: 'Learn about Patanjali\'s herbal product range and benefits.',
      demoVideoUrl: 'https://drive.google.com/uc?export=download&id=1gugP6WBRUnvFvJpJExFsf-pqAQ_mEULJ',
      reelVideoUrls: ['https://drive.google.com/uc?export=download&id=1gugP6WBRUnvFvJpJExFsf-pqAQ_mEULJ'],
      notes: [
        TrainingNote(title: 'Ayurveda', content: 'Patanjali products are based on ancient Ayurvedic principles.'),
      ],
      questions: [
        QuizQuestion(questionText: 'What is the core philosophy of Patanjali products?', options: ['Ayurveda', 'Synthetic', 'Fast Food', 'Luxury'], correctIndex: 0),
      ],
    );

    await addTrainingModule(parleGModule);
    await addTrainingModule(patanjaliModule);
  }
}
