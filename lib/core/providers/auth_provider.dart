import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';
import '../../core/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        _user = await _authService.getUserData(currentUser.uid);
      } else {
        _user = null;
      }
      _clearError();
    } catch (e) {
      _setError(e.toString());
      _user = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    _setLoading(true);
    try {
      _user = await _authService.signInWithEmailAndPassword(email, password);
      if (_user != null) {
        _clearError();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user_id', _user!.id);
        return true;
      } else {
        _setError('Đăng nhập thất bại');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> registerWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    _setLoading(true);
    try {
      _user = await _authService.registerWithEmailAndPassword(
        email,
        password,
        displayName,
      );
      if (_user != null) {
        _clearError();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user_id', _user!.id);
        return true;
      } else {
        _setError('Đăng ký thất bại');
        return false;
      }
    } catch (e) {
      if (e.toString().contains('permission-denied')) {
        _setError(
          'Lỗi quyền truy cập Firestore. Vui lòng kiểm tra cấu hình Firebase.',
        );
      } else if (e.toString().contains('network')) {
        _setError('Lỗi kết nối mạng. Vui lòng kiểm tra internet.');
      } else {
        _setError(e.toString());
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    try {
      await _authService.sendPasswordResetEmail(email);
      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _user = null;
      _clearError();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateUserData(UserModel userModel) async {
    _setLoading(true);
    try {
      await _authService.updateUserData(userModel);
      _user = userModel;
      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void listenToAuthChanges() {
    _authService.authStateChanges.listen((user) async {
      if (user != null) {
        _user = await _authService.getUserData(user.uid);
      } else {
        _user = null;
      }
      notifyListeners();
    });
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
