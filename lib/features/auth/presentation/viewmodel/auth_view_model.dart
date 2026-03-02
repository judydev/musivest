import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository_interface.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required IAuthRepository authRepository,
    this.isLinkingAccount = false,
    this.onLinkSuccess,
  }) : _authRepository = authRepository;

  final IAuthRepository _authRepository;

  /// When true, used for anonymous users adding an email (create account).
  final bool isLinkingAccount;

  /// Called after successful OTP verify when [isLinkingAccount] is true.
  final VoidCallback? onLinkSuccess;

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _otpSent = false;
  bool get otpSent => _otpSent;

  String _email = '';
  String get email => _email;

  Future<void> sendOtp(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      _setError('Please enter your email');
      return;
    }
    _clearError();
    _loading = true;
    notifyListeners();
    try {
      await _authRepository.sendOtp(email: trimmed);
      _email = trimmed;
      _otpSent = true;
    } catch (e, st) {
      _setError(e is Exception ? e.toString() : 'Failed to send code');
      debugPrintStack(stackTrace: st, label: e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> verifyOtp(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      _setError('Please enter the code');
      return;
    }
    if (_email.isEmpty) {
      _setError('Email missing');
      return;
    }
    _clearError();
    _loading = true;
    notifyListeners();
    try {
      await _authRepository.verifyOtp(email: _email, token: trimmed);
      _otpSent = false;
      _email = '';
      if (isLinkingAccount) {
        onLinkSuccess?.call();
      }
    } catch (e, st) {
      _setError(e is Exception ? e.toString() : 'Invalid or expired code');
      debugPrintStack(stackTrace: st, label: e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signInAnonymously() async {
    _clearError();
    _loading = true;
    notifyListeners();
    try {
      await _authRepository.signInAnonymously();
    } catch (e, st) {
      _setError(e is Exception ? e.toString() : 'Anonymous sign-in failed');
      debugPrintStack(stackTrace: st, label: e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void backToEmail() {
    _otpSent = false;
    _clearError();
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
