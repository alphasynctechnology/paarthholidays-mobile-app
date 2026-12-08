import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/api_service.dart';
import '../../../services/storage_service.dart';
import '../../home/home_screen.dart';
import 'add_profile_details_screen.dart';

class LoginController extends GetxController {
  final TextEditingController mobileController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

  final RxBool isLoading = false.obs;
  final RxBool isOtpSent = false.obs;
  final RxInt resendSecondsLeft = 0.obs;
  final RxString errorMessage = ''.obs;
  final RxString infoMessage = ''.obs;

  Timer? _resendTimer;
  String? _otpToken;

  final ApiService _apiService = ApiService();
  StorageService? _storageService;

  String get resendTimerText {
    final int min = resendSecondsLeft.value ~/ 60;
    final int sec = resendSecondsLeft.value % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _startResendTimer() {
    resendSecondsLeft.value = 120;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (resendSecondsLeft.value > 0) {
        resendSecondsLeft.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<StorageService> _storage() async {
    if (_storageService != null) return _storageService!;
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    return _storageService!;
  }

  bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  void clearMessages() {
    if (errorMessage.value.isNotEmpty) errorMessage.value = '';
  }

  void _showFeedback(
    BuildContext? context,
    String message, {
    bool isError = false,
  }) {
    if (isError) {
      errorMessage.value = message;
      infoMessage.value = '';
    } else {
      infoMessage.value = message;
      errorMessage.value = '';
    }

    if (context != null && context.mounted) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger != null) {
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
              backgroundColor:
                  isError ? Colors.red.shade700 : Colors.green.shade700,
            ),
          );
      }
    }
  }

  void clearOtpFields() {
    for (final c in otpControllers) {
      c.clear();
    }
  }

  /// Opens the iOS/Android keyboard on the first OTP box after fields appear.
  void focusFirstOtpField() {
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (isClosed) return;
        if (otpFocusNodes.isNotEmpty) {
          otpFocusNodes.first.requestFocus();
        }
      });
    });
  }

  void onOtpChanged(int index, String value) {
    clearMessages();

    if (value.length > 1) {
      // iOS SMS autofill / paste can deliver the full code into one field.
      _distributeOtp(value);
      return;
    }

    if (value.isNotEmpty && index < 5) {
      otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }

    if (index == 5 && value.isNotEmpty) {
      final otp = otpControllers.map((c) => c.text).join('');
      if (otp.length == 6) {
        otpFocusNodes[index].unfocus();
      }
    }
  }

  void _distributeOtp(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    for (var i = 0; i < otpControllers.length; i++) {
      otpControllers[i].text = i < digits.length ? digits[i] : '';
    }

    final focusIndex = digits.length.clamp(0, 5);
    if (digits.length >= 6) {
      otpFocusNodes[5].unfocus();
    } else {
      otpFocusNodes[focusIndex].requestFocus();
    }
  }

  Future<void> sendOtp([BuildContext? context]) async {
    if (isLoading.value) return;

    final mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      _showFeedback(context, 'Please enter your mobile number', isError: true);
      return;
    }

    if (mobile.length != 10 || !RegExp(r'^\d{10}$').hasMatch(mobile)) {
      _showFeedback(
        context,
        'Please enter a valid 10-digit mobile number',
        isError: true,
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    errorMessage.value = '';
    infoMessage.value = '';

    try {
      isLoading.value = true;
      final token = await _apiService.otpSignIn(mobile);
      if (isClosed) return;

      _otpToken = token;
      clearOtpFields();
      isOtpSent.value = true;
      _startResendTimer();
      focusFirstOtpField();
      _showFeedback(context, 'OTP sent to your mobile number');
    } catch (e) {
      if (!isClosed) {
        isOtpSent.value = false;
        _showFeedback(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  Future<void> verifyOtp([BuildContext? context]) async {
    if (isLoading.value) return;

    FocusManager.instance.primaryFocus?.unfocus();
    errorMessage.value = '';

    final mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      _showFeedback(context, 'Please enter your mobile number', isError: true);
      return;
    }

    final otp = otpControllers.map((c) => c.text.trim()).join('');
    if (otp.isEmpty) {
      _showFeedback(context, 'Please enter the OTP', isError: true);
      return;
    }
    if (otp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showFeedback(
        context,
        'Please enter a valid 6-digit OTP',
        isError: true,
      );
      return;
    }
    if (_otpToken == null || _otpToken!.isEmpty) {
      _showFeedback(
        context,
        'OTP token missing. Please request OTP again.',
        isError: true,
      );
      return;
    }

    try {
      isLoading.value = true;
      final result = await _apiService.validateOtp(token: _otpToken!, otp: otp);
      if (isClosed) return;

      final authToken = result['auth_token']?.toString().trim() ?? '';
      if (authToken.isEmpty) {
        throw Exception('Login failed. Please try again.');
      }

      final storage = await _storage();
      final profileCompleted = _asBool(result['is_profile_completed']);

      await storage.saveToken(authToken);
      await storage.saveMobile(mobile);
      await storage.saveLoginMethod('otp');
      await storage.saveIsProfileCompleted(profileCompleted);

      if (isClosed) return;
      isLoading.value = false;

      if (context != null && context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
      }
      if (Get.isSnackbarOpen) {
        Get.closeAllSnackbars();
      }

      if (profileCompleted) {
        if (context != null &&
            context.mounted &&
            Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else if (Get.key.currentState?.canPop() ?? false) {
          Get.back(result: true);
        } else {
          Get.offAll(() => HomeScreen());
        }
      } else {
        Get.offAll(() => AddProfileDetailsScreen(mobileNumber: mobile));
      }
    } catch (e) {
      if (!isClosed) {
        _showFeedback(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  void resendOtp([BuildContext? context]) {
    if (isLoading.value) return;
    if (mobileController.text.trim().isEmpty) {
      _showFeedback(
        context,
        'Please enter your mobile number first',
        isError: true,
      );
      return;
    }

    sendOtp(context);
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    mobileController.dispose();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final node in otpFocusNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
