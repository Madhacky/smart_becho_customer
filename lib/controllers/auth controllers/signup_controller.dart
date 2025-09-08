import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/views/auth/signup/otp_screen.dart';

class SignupController extends GetxController {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final isLoading = false.obs;
  final isFormValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(_validateForm);
    phoneController.addListener(_validateForm);
    emailController.addListener(_validateForm);
  }

  void _validateForm() {
    final name = nameController.text.trim();
    final phone = phoneController.text.replaceAll(' ', '');
    final email = emailController.text.trim();
    
    final isNameValid = name.length >= 2;
    final isPhoneValid = phone.length == 10 && RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone);
    final isEmailValid = email.isEmpty || GetUtils.isEmail(email);
    
    isFormValid.value = isNameValid && isPhoneValid && isEmailValid;
  }

  Future<void> createAccount() async {
    if (!isFormValid.value) return;
    
    isLoading.value = true;
    
    // Simulate API call for account creation
    await Future.delayed(const Duration(seconds: 2));
    
    isLoading.value = false;
    
    // Navigate to OTP screen for verification
    Get.to(() => OTPScreen(phoneNumber: phoneController.text));
  }

  void navigateToLogin() {
    Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
