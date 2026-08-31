import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import '../models/user_profile.dart';
import '../models/campaign.dart';
import '../models/submission.dart';
import '../models/training_model.dart';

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
    return _db.collection('campaigns').snapshots().map((snapshot) {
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

  // Admin Methods
  Future<void> addBrand(String name, String logoUrl, String description) async {
    await _db.collection('brands').add({
      'name': name,
      'logoUrl': logoUrl,
      'description': description,
    });
  }

  Future<void> addTrainingModule(TrainingModuleModel module) async {
    await _db.collection('training_modules').add(module.toMap());
  }

  Future<void> addCampaign(Campaign campaign) async {
    await _db.collection('campaigns').add(campaign.toMap());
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

  Future<void> processSubmission(String submissionId, String agentId, bool isApproved, double amount) async {
    final status = isApproved ? 'approved' : 'rejected';
    
    WriteBatch batch = _db.batch();
    
    // Update Submission status
    batch.update(_db.collection('submissions').doc(submissionId), {'status': status});
    
    if (isApproved) {
      // Update User Wallet
      DocumentReference userRef = _db.collection('users').doc(agentId);
      batch.update(userRef, {
        'walletBalance': FieldValue.increment(amount),
        'totalEarned': FieldValue.increment(amount),
        'pendingCredits': FieldValue.increment(-amount),
      });
    }
    
    await batch.commit();
  }
}
