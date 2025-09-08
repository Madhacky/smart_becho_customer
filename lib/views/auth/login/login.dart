import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/controllers/auth%20controllers/login_controller.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.put(LoginController());

    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: const Color(0xFFF5F3FF),
        body: Stack(
          children: [
            // Background curved shape
            Container(
              height: MediaQuery.of(context).size.height * 0.3,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.only(
                  //  bottomLeft: Radius.circular(80),
                  bottomRight: Radius.circular(270),
                ),
              ),
            ),
      
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
      
                    // Title in white section
                    const Text(
                      'What Is Your Phone\nNumber?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
      
                    const SizedBox(height: 80),
      
                    // Phone input card
                    Column(
                      children: [
                        const SizedBox(height: 16),
      
                         Text(
                          'Please enter your phone number to verify\nyour account',
                          style: AppStyles.custom(
                            color: Colors.black,
                            size: 16,
                           // height: 1.4,
                            weight:FontWeight.w500 
                          ),
                        ),
                        const SizedBox(height: 16),
      
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Phone input
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    // Country code section
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          right: BorderSide(
                                            color: Color(0xFFE5E7EB),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      child: SvgPicture.asset(
                                        'assets/svgs/india_flag.svg',
                                        width: 20,
                                        height: 20,
                                        semanticsLabel: 'Logo', // Accessibility
                                      ),
                                    ),
      
                                    // Phone input
                                    Expanded(
                                      child: TextFormField(
                                        controller: controller.phoneController,
                                        keyboardType: TextInputType.phone,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(10),
                                        
                                        ],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF111827),
                                          letterSpacing: 1,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: '99 999 99 99',
                                          hintStyle: TextStyle(
                                            color: Color(0xFFD1D5DB),
                                            fontSize: 16,
                                          ),
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
      
                              const SizedBox(height: 24),
      
                              // Send button
                              Obx(
                                () => Container(
                                  width: double.infinity,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    gradient:
                                        controller.isPhoneValid.value
                                            ? const LinearGradient(
                                              colors: [
                                                Color(0xFF6366F1),
                                                Color(0xFF8B5CF6),
                                              ],
                                            )
                                            : null,
                                    color:
                                        controller.isPhoneValid.value
                                            ? null
                                            : const Color(0xFFE5E7EB),
                                    borderRadius: BorderRadius.circular(27),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap:
                                          controller.isPhoneValid.value &&
                                                  !controller.isLoading.value
                                              ? controller.sendOTP
                                              : null,
                                      borderRadius: BorderRadius.circular(27),
                                      child: Center(
                                        child:
                                            controller.isLoading.value
                                                ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                                : Text(
                                                  'Send Verification Code',
                                                  style: TextStyle(
                                                    color:
                                                        controller
                                                                .isPhoneValid
                                                                .value
                                                            ? Colors.white
                                                            : const Color(
                                                              0xFF9CA3AF,
                                                            ),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
      
                    const Spacer(),
      
                    // Skip button
                    Center(
                      child: TextButton(
                        onPressed: () {
                          // Handle skip
                        },
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
      
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class PhoneNumberFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     String newText = newValue.text.replaceAll(' ', '');

//     if (newText.length > 10) {
//       newText = newText.substring(0, 10);
//     }

//     // Format as XXXXX XXXXX
//     if (newText.length > 5) {
//       newText = '${newText.substring(0, 5)} ${newText.substring(5)}';
//     }

//     return TextEditingValue(
//       text: newText,
//       selection: TextSelection.collapsed(offset: newText.length),
//     );
//   }
// }
