import 'enums.dart';

class UserModel {
  final String id;
  final String name;
  final UserRole role;
  final KycStatus kycStatus;
  final double walletBalance;
  final double pendingCredits;
  final double totalEarned;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.kycStatus,
    this.walletBalance = 0.0,
    this.pendingCredits = 0.0,
    this.totalEarned = 0.0,
    this.photoUrl,
  });

  UserModel copyWith({
    String? id,
    String? name,
    UserRole? role,
    KycStatus? kycStatus,
    double? walletBalance,
    double? pendingCredits,
    double? totalEarned,
    String? photoUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      kycStatus: kycStatus ?? this.kycStatus,
      walletBalance: walletBalance ?? this.walletBalance,
      pendingCredits: pendingCredits ?? this.pendingCredits,
      totalEarned: totalEarned ?? this.totalEarned,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.name,
      'kycStatus': kycStatus.name,
      'walletBalance': walletBalance,
      'pendingCredits': pendingCredits,
      'totalEarned': totalEarned,
      'photoUrl': photoUrl,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      role: UserRole.values.byName(json['role'] as String),
      kycStatus: KycStatus.values.byName(json['kycStatus'] as String),
      walletBalance: (json['walletBalance'] as num).toDouble(),
      pendingCredits: (json['pendingCredits'] as num).toDouble(),
      totalEarned: (json['totalEarned'] as num).toDouble(),
      photoUrl: json['photoUrl'] as String?,
    );
  }
}
