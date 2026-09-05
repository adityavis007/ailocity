class Campaign {
  final String id;
  final String campaignId;
  final String title;
  final String brandName;
  final int payoutPerVisit;
  final String description;
  final String status; // active, inactive, expired
  final String location;
  final String instructions;
  final String imageUrl;
  final DateTime createdOn;
  final DateTime startDate;
  final DateTime endDate;
  final int taskCount;
  final int creditsPerTask;
  final List<String> registeredUsers;
  final String? trainingId;
  final bool approvalRequired;

  Campaign({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.brandName,
    required this.payoutPerVisit,
    required this.description,
    required this.status,
    required this.imageUrl,
    required this.createdOn,
    required this.startDate,
    required this.endDate,
    this.taskCount = 5,
    this.creditsPerTask = 50,
    this.location = "Pan India",
    this.instructions = "",
    this.registeredUsers = const [],
    this.trainingId,
    this.approvalRequired = true,
  });

  factory Campaign.fromMap(Map<String, dynamic> map, String docId) {
    return Campaign(
      id: docId,
      campaignId: map['campaignId'] ?? '',
      title: map['title'] ?? '',
      brandName: map['brandName'] ?? '',
      payoutPerVisit: (map['payoutPerVisit'] as num?)?.toInt() ?? 0,
      description: map['description'] ?? '',
      status: map['status'] ?? 'inactive',
      location: map['location'] ?? 'Pan India',
      instructions: map['instructions'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdOn: map['createdOn'] != null 
          ? (map['createdOn'] as dynamic).toDate() 
          : DateTime.now(),
      startDate: map['startDate'] != null 
          ? (map['startDate'] as dynamic).toDate() 
          : (map['createdOn'] != null ? (map['createdOn'] as dynamic).toDate() : DateTime.now()),
      endDate: map['endDate'] != null 
          ? (map['endDate'] as dynamic).toDate() 
          : DateTime.now().add(const Duration(days: 30)),
      taskCount: map['taskCount'] ?? 5,
      creditsPerTask: map['creditsPerTask'] ?? 50,
      registeredUsers: List<String>.from(map['registeredUsers'] ?? []),
      trainingId: map['trainingId'],
      approvalRequired: map['approvalRequired'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'campaignId': campaignId,
      'title': title,
      'brandName': brandName,
      'payoutPerVisit': payoutPerVisit,
      'description': description,
      'status': status,
      'location': location,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'createdOn': createdOn,
      'startDate': startDate,
      'endDate': endDate,
      'taskCount': taskCount,
      'creditsPerTask': creditsPerTask,
      'registeredUsers': registeredUsers,
      'trainingId': trainingId,
      'approvalRequired': approvalRequired,
    };
  }
}
