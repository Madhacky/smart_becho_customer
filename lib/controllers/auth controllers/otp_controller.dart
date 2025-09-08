import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';
import 'package:smart_becho_customer/views/dashboard/customer_dashboard.dart';

class OTPController extends GetxController {
  final List<TextEditingController> otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());
  final isLoading = false.obs;
  final countdown = 60.obs;
  final canResend = false.obs;
  final String phoneNumber;

  OTPController({required this.phoneNumber});

  @override
  void onInit() {
    super.onInit();
    startCountdown();
  }

  void startCountdown() {
    countdown.value = 60;
    canResend.value = false;
    
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      countdown.value--;
      if (countdown.value == 0) {
        canResend.value = true;
        return false;
      }
      return true;
    });
  }

  void onOTPChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    }
    
    if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    // Auto verify when all fields are filled
    if (otpControllers.every((controller) => controller.text.isNotEmpty)) {
      verifyOTP();
    }
  }

  Future<void> verifyOTP() async {
    final otp = otpControllers.map((controller) => controller.text).join();
    if (otp.length != 6) return;

    isLoading.value = true;
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    
    isLoading.value = false;
    
    // Navigate to dashboard (replace with your dashboard route)
    Get.offAllNamed(AppRoutes.dashboard);
  }

  Future<void> resendOTP() async {
    if (!canResend.value) return;
    
    // Clear existing OTP
    for (var controller in otpControllers) {
      controller.clear();
    }
    focusNodes[0].requestFocus();
    
    startCountdown();
    
    Get.snackbar(
      'OTP Sent',
      'A new OTP has been sent to your phone',
      backgroundColor: Colors.white,
      colorText: const Color(0xFF111827),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle, color: Color(0xFF10B981)),
    );
  }

  @override
  void onClose() {
    for (var controller in otpControllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    super.onClose();
  }
}