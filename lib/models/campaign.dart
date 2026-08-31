class Campaign {
  final String id; // Document ID
  final String campaignId; // Custom ID like camp_01
  final String title;
  final String brandName;
  final int payoutPerVisit;
  final String description;
  final String status;
  final String location;
  final String instructions;

  Campaign({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.brandName,
    required this.payoutPerVisit,
    required this.description,
    required this.status,
    this.location = "Pan India",
    this.instructions = "",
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
    };
  }
}
