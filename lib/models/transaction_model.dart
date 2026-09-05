import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionStatus { pending, completed, rejected, processed }
enum TransactionType { credit, debit }

class TransactionModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionStatus status;
  final DateTime timestamp;
  final String? relatedId; // Submission ID or Withdrawal ID

  TransactionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.status,
    required this.timestamp,
    this.relatedId,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'amount': amount,
      'type': type.name,
      'status': status.name,
      'timestamp': FieldValue.serverTimestamp(),
      'relatedId': relatedId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: TransactionType.values.byName(map['type'] ?? 'credit'),
      status: TransactionStatus.values.byName(map['status'] ?? 'completed'),
      timestamp: map['timestamp'] != null 
          ? (map['timestamp'] as Timestamp).toDate() 
          : DateTime.now(),
      relatedId: map['relatedId'],
    );
  }
}
