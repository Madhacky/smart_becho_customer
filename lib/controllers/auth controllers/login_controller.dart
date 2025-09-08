import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/core/services/shareprefs_services.dart';
import 'package:smart_becho_customer/views/auth/signup/otp_screen.dart';
import 'package:smart_becho_customer/views/auth/signup/sign_up_screen.dart';

class LoginController extends GetxController {
  final phoneController = TextEditingController();
  final isLoading = false.obs;
  final isPhoneValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    phoneController.addListener(_validatePhone);
  }

  void _validatePhone() {
    final phone = phoneController.text.replaceAll(' ', '');
    isPhoneValid.value =
        phone.length == 10 && RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone);
  }

  Future<void> sendOTP() async {
    if (!isPhoneValid.value) return;

    isLoading.value = true;

    // Simulate API call
    await SharedPreferencesHelper.setPhoneNumber(phoneController.text);

    await Future.delayed(const Duration(seconds: 2));

    isLoading.value = false;

    Get.to(() => OTPScreen(phoneNumber: phoneController.text));
  }

  void navigateToSignup() {
    Get.to(() => const SignupScreen());
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
