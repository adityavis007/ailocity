import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/enums.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  // Set to false by default so Google users must verify OTP once per app launch
  bool _isSessionVerified = false;

  UserModel? get user => _user;
  bool get isSessionVerified => _isSessionVerified;

  void setSessionVerified(bool verified) {
    _isSessionVerified = verified;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void updateFromProfile(String uid, String? name, bool isKycVerified, String? photoUrl) {
    final role = _user?.role ?? UserRole.agent;
    final wallet = _user?.walletBalance ?? 0.0;
    final pending = _user?.pendingCredits ?? 0.0;
    final earned = _user?.totalEarned ?? 0.0;

    _user = UserModel(
      id: uid,
      name: name ?? "User",
      role: role,
      kycStatus: isKycVerified ? KycStatus.approved : KycStatus.pending,
      walletBalance: wallet,
      pendingCredits: pending,
      totalEarned: earned,
      photoUrl: photoUrl,
    );
    notifyListeners();
  }

  void switchRole() {
    if (_user == null) return;
    
    final newRole = _user!.role == UserRole.agent ? UserRole.manager : UserRole.agent;
    _user = _user!.copyWith(role: newRole);
    notifyListeners();
  }

  // Helper methods to update wallet
  void updateWalletAfterApproval(double amount) {
    if (_user == null) return;
    _user = _user!.copyWith(
      walletBalance: _user!.walletBalance + amount,
      pendingCredits: _user!.pendingCredits - amount,
      totalEarned: _user!.totalEarned + amount,
    );
    notifyListeners();
  }

  void addPendingCredits(double amount) {
    if (_user == null) return;
    _user = _user!.copyWith(pendingCredits: _user!.pendingCredits + amount);
    notifyListeners();
  }
}
