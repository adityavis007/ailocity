class AuthResponse {
  final bool success;
  final String? token;
  final UserInfo? user;
  final String? message;
  final String? error;

  AuthResponse({required this.success, this.token, this.user, this.message, this.error});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return AuthResponse(
      success: json['success'] ?? false,
      token: json['token'] ?? (data != null ? data['token'] : null),
      message: json['message'],
      error: json['error'],
      user: data != null && data['user'] != null 
          ? UserInfo.fromJson(data['user']) 
          : (json['user'] != null ? UserInfo.fromJson(json['user']) : null),
    );
  }
}

class UserInfo {
  final String id;
  final String name;
  final String email;
  final String? role;
  final String? trainingStatus;
  final int? creditsBalance;

  UserInfo({
    required this.id, 
    required this.name, 
    required this.email, 
    this.role,
    this.trainingStatus,
    this.creditsBalance,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'],
      trainingStatus: json['trainingStatus'],
      creditsBalance: json['creditsBalance'],
    );
  }
}
