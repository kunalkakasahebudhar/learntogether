import 'package:flutter/material.dart';
import 'dart:async';

class VerificationProvider extends ChangeNotifier {
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());

  bool _isLoading = false;
  String? _errorMessage;
  int _resendTimer = 0;
  Timer? _timer;
  String _phoneNumber = '';

  // Getters
  List<TextEditingController> get otpControllers => _otpControllers;
  List<FocusNode> get focusNodes => _focusNodes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get resendTimer => _resendTimer;
  String get phoneNumber => _phoneNumber;
  bool get canResend => _resendTimer == 0;

  // Get complete OTP
  String get otp {
    return _otpControllers.map((controller) => controller.text).join();
  }

  // Check if OTP is complete
  bool get isOtpComplete {
    return otp.length == 4 && otp.split('').every((char) => char.isNotEmpty);
  }

  // Set phone number
  void setPhoneNumber(String number) {
    _phoneNumber = number;
    notifyListeners();
  }

  // Start resend timer
  void startResendTimer({int seconds = 60}) {
    _resendTimer = seconds;
    notifyListeners();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        _resendTimer--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  // Handle OTP input change
  void onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }
    notifyListeners();
  }

  // Handle backspace
  void onOtpBackspace(int index) {
    if (index > 0 && _otpControllers[index].text.isEmpty) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  // Verify OTP
  Future<bool> verifyOtp() async {
    if (!isOtpComplete) {
      _errorMessage = 'Please enter complete OTP';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // TODO: Implement actual OTP verification API call
      await Future.delayed(const Duration(seconds: 2));

      // Simulate verification
      if (otp == '1234') {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid OTP. Please try again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Verification failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Resend OTP
  Future<bool> resendOtp() async {
    if (!canResend) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // TODO: Implement actual resend OTP API call
      await Future.delayed(const Duration(seconds: 1));

      _isLoading = false;
      startResendTimer();
      clearOtp();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to resend OTP: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear OTP fields
  void clearOtp() {
    for (var controller in _otpControllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Dispose resources
  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }
}
