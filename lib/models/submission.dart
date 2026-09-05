import 'package:cloud_firestore/cloud_firestore.dart';

class Submission {
  final String id;
  final String agentId;
  final String agentName;
  final String shopName; 
  final String campaignId;
  final String? taskId; 
  final double credits; // Added field
  final String selfieUrl;
  final double latitude;
  final double longitude;
  final String status; // "pending" / "approved"
  final String objections;
  final DateTime timestamp;

  Submission({
    required this.id,
    required this.agentId,
    this.agentName = "Unknown",
    this.shopName = "", 
    required this.campaignId,
    this.taskId, 
    this.credits = 0.0, // Added field
    required this.selfieUrl,
    required this.latitude,
    required this.longitude,
    this.status = "pending",
    this.objections = "",
    required this.timestamp,
  });

  factory Submission.fromMap(Map<String, dynamic> map, String docId) {
    return Submission(
      id: docId,
      agentId: map['agent_id'] ?? '',
      agentName: map['agent_name'] ?? 'Unknown',
      shopName: map['shop_name'] ?? '', 
      campaignId: map['campaign_id'] ?? '',
      taskId: map['task_id'], 
      credits: (map['credits'] as num?)?.toDouble() ?? 0.0, // Added field
      selfieUrl: map['selfie_url'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'pending',
      objections: map['objections'] ?? '',
      timestamp: map['timestamp'] != null 
          ? (map['timestamp'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'agent_id': agentId,
      'agent_name': agentName,
      'shop_name': shopName, 
      'campaign_id': campaignId,
      'task_id': taskId, 
      'credits': credits, // Added field
      'selfie_url': selfieUrl,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'objections': objections,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}
