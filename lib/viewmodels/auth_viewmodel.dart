import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:smart_study_companion/models/user_model.dart';
import 'package:smart_study_companion/repositories/auth_repository.dart';
import 'package:smart_study_companion/services/notification_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  AuthViewModel() {
    _initCurrentUser();
  }

  Future<void> _initCurrentUser() async {
    try {
      _currentUser = await _authRepository.getCurrentUser();
      if (_currentUser != null) {
        await NotificationService().updateDailyReminder(
          _currentUser!.notificationsEnabled,
          _currentUser!.reminderTime,
        );
      }
    } catch (_) {
      // Silently ignore init errors — user will simply see the welcome screen
    } finally {
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      _currentUser = await _authRepository.login(email, password);
      if (_currentUser != null) {
        await NotificationService().updateDailyReminder(
          _currentUser!.notificationsEnabled,
          _currentUser!.reminderTime,
        );
      }
      return true;
    } catch (e) {
      _setError(_friendlyError(e));
      return false;
    } finally {
      // ── FIX: always stop loading, even if an exception was thrown ──────────
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String classSelection,
    String? semester,
    Uint8List? profileImageBytes,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      _currentUser = await _authRepository.signUp(
        fullName: fullName,
        email: email,
        password: password,
        classSelection: classSelection,
        semester: semester,
        profileImageBytes: profileImageBytes,
      );
      return true;
    } catch (e) {
      _setError(_friendlyError(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authRepository.logout();
      _currentUser = null;
      _setError(null);
    } catch (e) {
      _setError(_friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? classSelection,
    String? semester,
    Uint8List? profileImageBytes,
    bool? notificationsEnabled,
    String? reminderTime,
  }) async {
    if (_currentUser == null) return false;
    _setLoading(true);
    _setError(null);
    try {
      _currentUser = await _authRepository.updateProfile(
        _currentUser!,
        fullName: fullName,
        classSelection: classSelection,
        semester: semester,
        profileImageBytes: profileImageBytes,
        notificationsEnabled: notificationsEnabled,
        reminderTime: reminderTime,
      );
      if (_currentUser != null) {
        await NotificationService().updateDailyReminder(
          _currentUser!.notificationsEnabled,
          _currentUser!.reminderTime,
        );
      }
      return true;
    } catch (e) {
      _setError(_friendlyError(e));
      return false;
    } finally {
      // ── FIX: guarantees spinner stops even when Storage/Firestore throw ─────
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Strips noisy "Exception: " prefixes from error messages.
  String _friendlyError(Object e) {
    String msg = e.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.replaceFirst('Exception: ', '');
    }
    return msg;
  }
}
