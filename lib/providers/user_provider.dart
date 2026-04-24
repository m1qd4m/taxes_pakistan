import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }

  Future<bool> updateProfile(String name, String userType) async {
    _isLoading = true;
    notifyListeners();

    AuthService authService = AuthService();
    bool success = await authService.updateProfile(name, userType);

    if (success && authService.userModel != null) {
      _user = authService.userModel;
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }
}
