import 'enums.dart';

class TaskModel {
  final String id;
  final String title;
  final String campaignName;
  final double payoutAmount;
  final TaskStatus status;
  final String? assignedAgentId;
  final String? customerIntent;
  final String? objections;
  final String? selfieUrl;
  final double? latitude;
  final double? longitude;

  TaskModel({
    required this.id,
    required this.title,
    required this.campaignName,
    required this.payoutAmount,
    this.status = TaskStatus.available,
    this.assignedAgentId,
    this.customerIntent,
    this.objections,
    this.selfieUrl,
    this.latitude,
    this.longitude,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? campaignName,
    double? payoutAmount,
    TaskStatus? status,
    String? assignedAgentId,
    String? customerIntent,
    String? objections,
    String? selfieUrl,
    double? latitude,
    double? longitude,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      campaignName: campaignName ?? this.campaignName,
      payoutAmount: payoutAmount ?? this.payoutAmount,
      status: status ?? this.status,
      assignedAgentId: assignedAgentId ?? this.assignedAgentId,
      customerIntent: customerIntent ?? this.customerIntent,
      objections: objections ?? this.objections,
      selfieUrl: selfieUrl ?? this.selfieUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'campaignName': campaignName,
      'payoutAmount': payoutAmount,
      'status': status.name,
      'assignedAgentId': assignedAgentId,
      'customerIntent': customerIntent,
      'objections': objections,
      'selfieUrl': selfieUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      campaignName: json['campaignName'] as String,
      payoutAmount: (json['payoutAmount'] as num).toDouble(),
      status: TaskStatus.values.byName(json['status'] as String),
      assignedAgentId: json['assignedAgentId'] as String?,
      customerIntent: json['customerIntent'] as String?,
      objections: json['objections'] as String?,
      selfieUrl: json['selfieUrl'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
