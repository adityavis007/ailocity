import 'package:cloud_firestore/cloud_firestore.dart';

class Submission {
  final String id;
  final String agentId;
  final String agentName;
  final String campaignId;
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
    required this.campaignId,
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
      campaignId: map['campaign_id'] ?? '',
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
      'campaign_id': campaignId,
      'selfie_url': selfieUrl,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'objections': objections,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}
