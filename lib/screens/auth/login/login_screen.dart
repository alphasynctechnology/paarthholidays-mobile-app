import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../home/home_screen.dart';
import 'login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final String _controllerTag;
  late final LoginController controller;

  @override
  void initState() {
    super.initState();
    _controllerTag = 'login_${identityHashCode(this)}';
    controller = Get.put(LoginController(), tag: _controllerTag);
  }

  @override
  void dispose() {
    Get.delete<LoginController>(tag: _controllerTag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8F3), // Very light orange tint
              Color(0xFFFFF5F0), // Even lighter orange tint
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: constraints.maxHeight * 0.02),
                            // Logo Section with enhanced styling
                            Container(
                              padding: const EdgeInsets.all(0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/images/paarth_logo_3.png',
                                width: 220,
                                height: 200,
                              ),
                            ),
                            const SizedBox(height: 28),
                            // Welcome Title and Subtitle
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'Welcome Back!',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sign in to continue your journey',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Mobile Number Field
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone_android,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Mobile Number',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: controller.mobileController,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(10),
                                    ],
                                    onChanged: (value) {
                                      controller.clearMessages();
                                      if (controller.isOtpSent.value) {
                                        controller.isOtpSent.value = false;
                                        controller.clearOtpFields();
                                      }
                                      if (value.length == 10) {
                                        FocusScope.of(context).unfocus();
                                      }
                                    },
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your mobile number',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 16,
                                      ),
                                      counterText: '',
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 18,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.kSurfaceColor,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(
                                          color: AppColors.primary,
                                          width: 2,
                                        ),
                                      ),
                                      prefixIcon: Container(
                                        margin: const EdgeInsets.only(
                                          right: 12,
                                        ),
                                        padding: const EdgeInsets.all(14),
                                        child: Text(
                                          '+91',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // OTP Field - Initially Hidden
                            Obx(
                              () => controller.isOtpSent.value
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.lock_outline,
                                              color: AppColors.primary,
                                              size: 20,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Enter OTP',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        AutofillGroup(
                                          child: Row(
                                            children: List.generate(6, (index) {
                                              return Expanded(
                                                child: Container(
                                                  height: 56,
                                                  margin: EdgeInsets.only(
                                                    left: index == 0 ? 0 : 4,
                                                    right: index == 5 ? 0 : 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      16,
                                                    ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.grey
                                                            .withValues(
                                                          alpha: 0.1,
                                                        ),
                                                        blurRadius: 8,
                                                        offset:
                                                            const Offset(0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: TextField(
                                                    controller: controller
                                                        .otpControllers[index],
                                                    focusNode: controller
                                                        .otpFocusNodes[index],
                                                    keyboardType:
                                                        const TextInputType
                                                            .numberWithOptions(
                                                      signed: false,
                                                      decimal: false,
                                                    ),
                                                    textInputAction: index < 5
                                                        ? TextInputAction.next
                                                        : TextInputAction.done,
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                    cursorColor:
                                                        AppColors.primary,
                                                    showCursor: true,
                                                    enableSuggestions: false,
                                                    autocorrect: false,
                                                    enableIMEPersonalizedLearning:
                                                        false,
                                                    smartDashesType:
                                                        SmartDashesType
                                                            .disabled,
                                                    smartQuotesType:
                                                        SmartQuotesType
                                                            .disabled,
                                                    autofillHints: index == 0
                                                        ? const [
                                                            AutofillHints
                                                                .oneTimeCode,
                                                          ]
                                                        : null,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      LengthLimitingTextInputFormatter(
                                                        index == 0 ? 6 : 1,
                                                      ),
                                                    ],
                                                    decoration: InputDecoration(
                                                      counterText: '',
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                        horizontal: 4,
                                                        vertical: 14,
                                                      ),
                                                      filled: true,
                                                      fillColor: Colors.white,
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        borderSide:
                                                            BorderSide.none,
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        borderSide:
                                                            BorderSide.none,
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        borderSide:
                                                            const BorderSide(
                                                          color:
                                                              AppColors.primary,
                                                          width: 2,
                                                        ),
                                                      ),
                                                    ),
                                                    onTap: () {
                                                      controller
                                                          .otpFocusNodes[index]
                                                          .requestFocus();
                                                    },
                                                    onChanged: (value) =>
                                                        controller.onOtpChanged(
                                                      index,
                                                      value,
                                                    ),
                                                    onSubmitted: (_) {
                                                      if (index < 5) {
                                                        controller
                                                            .otpFocusNodes[
                                                                index + 1]
                                                            .requestFocus();
                                                      } else {
                                                        controller
                                                            .verifyOtp(context);
                                                      }
                                                    },
                                                  ),
                                                ),
                                              );
                                            }),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            // Inline Error / Status Message
                            Obx(() {
                              final err = controller.errorMessage.value;
                              final info = controller.infoMessage.value;
                              if (err.isEmpty && info.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              final isError = err.isNotEmpty;
                              final text = isError ? err : info;
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(top: 16),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isError
                                      ? Colors.red.shade50
                                      : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isError
                                        ? Colors.red.shade200
                                        : Colors.green.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isError
                                          ? Icons.error_outline
                                          : Icons.check_circle_outline,
                                      size: 20,
                                      color: isError
                                          ? Colors.red.shade700
                                          : Colors.green.shade700,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: TextStyle(
                                          color: isError
                                              ? Colors.red.shade900
                                              : Colors.green.shade900,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 24),
                            // Send OTP Button - Hidden after OTP is sent
                            Obx(
                              () => !controller.isOtpSent.value
                                  ? _PrimaryAuthButton(
                                      isLoading: controller.isLoading.value,
                                      icon: Icons.send,
                                      label: 'Send OTP',
                                      loadingLabel: 'Sending OTP...',
                                      onPressed: () =>
                                          controller.sendOtp(context),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            // Verify OTP Button - Initially Hidden
                            Obx(
                              () => controller.isOtpSent.value
                                  ? _PrimaryAuthButton(
                                      isLoading: controller.isLoading.value,
                                      icon: Icons.verified,
                                      label: 'Verify OTP',
                                      loadingLabel: 'Verifying OTP...',
                                      onPressed: () =>
                                          controller.verifyOtp(context),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            // Resend OTP section
                            Obx(() {
                              if (!controller.isOtpSent.value) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: controller.resendSecondsLeft.value > 0
                                    ? Center(
                                        child: Text(
                                          'Resend OTP in ${controller.resendTimerText}',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: TextButton.icon(
                                          onPressed: controller.isLoading.value
                                              ? null
                                              : () =>
                                                  controller.resendOtp(context),
                                          icon: const Icon(
                                            Icons.refresh,
                                            size: 18,
                                            color: AppColors.primary,
                                          ),
                                          label: const Text(
                                            'Resend OTP',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                              );
                            }),
                            const SizedBox(height: 24),
                            TextButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop(false);
                                } else {
                                  Get.offAll(() => HomeScreen());
                                }
                              },
                              child: Text(
                                'Continue browsing',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PrimaryAuthButton extends StatelessWidget {
  final bool isLoading;
  final IconData icon;
  final String label;
  final String loadingLabel;
  final VoidCallback onPressed;

  const _PrimaryAuthButton({
    required this.isLoading,
    required this.icon,
    required this.label,
    required this.loadingLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.kPrimaryVariant,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    loadingLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
