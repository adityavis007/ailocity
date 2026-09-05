import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/enums.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  // Default to true so existing (persisted) sessions skip OTP verification on app restart.
  // Fresh logins via login_option_screen.dart will explicitly set this to false.
  bool _isSessionVerified = true;
  bool _isProfileComplete = false;

  UserModel? get user => _user;
  bool get isSessionVerified => _isSessionVerified;
  bool get isProfileComplete => _isProfileComplete;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isSessionVerified = prefs.getBool('isSessionVerified') ?? true;
    _isProfileComplete = prefs.getBool('isProfileComplete') ?? false;
    notifyListeners();
  }

  Future<void> setSessionVerified(bool verified) async {
    _isSessionVerified = verified;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSessionVerified', verified);
    notifyListeners();
  }

  Future<void> setProfileComplete(bool complete) async {
    _isProfileComplete = complete;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isProfileComplete', complete);
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  Future<void> signOut() async {
    _user = null;
    _isSessionVerified = false;
    _isProfileComplete = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isSessionVerified');
    await prefs.remove('isProfileComplete');
    notifyListeners();
  }

  void updateFromProfile(
    String uid, 
    String? name, 
    bool isKycVerified, 
    String? photoUrl,
    double wallet,
    double pending,
    double earned,
  ) {
    final role = _user?.role ?? UserRole.agent;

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
