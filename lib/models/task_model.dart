import 'enums.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final double credits;
  final DateTime startDate;
  final DateTime endDate;
  final String category;
  final List<String> steps;
  final double locationRadius; // in km
  final List<String> requirements;
  final TaskStatus status;
  final String? assignedAgentId;
  final DateTime? acceptedAt;
  final DateTime? submittedAt;
  final DateTime? approvedAt; // Added field
  final DateTime? rejectedAt; // Added field
  final String? campaignId;
  final String? rejectionReason; // Added field

  // Submission Data (Added back for UI consistency)
  final String? selfieUrl;
  final double? latitude;
  final double? longitude;
  final String? customerIntent;
  final String? objections;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.credits,
    required this.startDate,
    required this.endDate,
    this.category = "Promotion",
    this.steps = const [],
    this.locationRadius = 3.0,
    this.requirements = const [],
    this.status = TaskStatus.available,
    this.assignedAgentId,
    this.acceptedAt,
    this.submittedAt,
    this.approvedAt,
    this.rejectedAt,
    this.campaignId,
    this.rejectionReason,
    this.selfieUrl,
    this.latitude,
    this.longitude,
    this.customerIntent,
    this.objections,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    double? credits,
    DateTime? startDate,
    DateTime? endDate,
    String? category,
    List<String>? steps,
    double? locationRadius,
    List<String>? requirements,
    TaskStatus? status,
    String? assignedAgentId,
    DateTime? acceptedAt,
    DateTime? submittedAt,
    DateTime? approvedAt,
    DateTime? rejectedAt,
    String? campaignId,
    String? rejectionReason,
    String? selfieUrl,
    double? latitude,
    double? longitude,
    String? customerIntent,
    String? objections,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      credits: credits ?? this.credits,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      category: category ?? this.category,
      steps: steps ?? this.steps,
      locationRadius: locationRadius ?? this.locationRadius,
      requirements: requirements ?? this.requirements,
      status: status ?? this.status,
      assignedAgentId: assignedAgentId ?? this.assignedAgentId,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      campaignId: campaignId ?? this.campaignId,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      selfieUrl: selfieUrl ?? this.selfieUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      customerIntent: customerIntent ?? this.customerIntent,
      objections: objections ?? this.objections,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'credits': credits,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'category': category,
      'steps': steps,
      'locationRadius': locationRadius,
      'requirements': requirements,
      'status': status.name,
      'assignedAgentId': assignedAgentId,
      'acceptedAt': acceptedAt?.toIso8601String(),
      'submittedAt': submittedAt?.toIso8601String(),
      'approvedAt': approvedAt?.toIso8601String(),
      'rejectedAt': rejectedAt?.toIso8601String(),
      'campaignId': campaignId,
      'rejectionReason': rejectionReason,
      'selfieUrl': selfieUrl,
      'latitude': latitude,
      'longitude': longitude,
      'customerIntent': customerIntent,
      'objections': objections,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      try {
        return DateTime.parse(val.toString());
      } catch (e) {
        return DateTime.now();
      }
    }

    return TaskModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      credits: (map['credits'] as num?)?.toDouble() ?? 0.0,
      startDate: parseDate(map['startDate']),
      endDate: parseDate(map['endDate']),
      category: map['category'] ?? 'Promotion',
      steps: List<String>.from(map['steps'] ?? []),
      locationRadius: (map['locationRadius'] as num?)?.toDouble() ?? 3.0,
      requirements: List<String>.from(map['requirements'] ?? []),
      status: TaskStatus.values.byName(map['status'] ?? 'available'),
      assignedAgentId: map['assignedAgentId'],
      acceptedAt: map['acceptedAt'] != null ? parseDate(map['acceptedAt']) : null,
      submittedAt: map['submittedAt'] != null ? parseDate(map['submittedAt']) : null,
      approvedAt: map['approvedAt'] != null ? parseDate(map['approvedAt']) : null,
      rejectedAt: map['rejectedAt'] != null ? parseDate(map['rejectedAt']) : null,
      campaignId: map['campaignId'],
      rejectionReason: map['rejectionReason'],
      selfieUrl: map['selfieUrl'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      customerIntent: map['customerIntent'],
      objections: map['objections'],
    );
  }
}
