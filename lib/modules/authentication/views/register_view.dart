import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: controller.registerFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Join Property Management System',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select your account role to customize your experience.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Role Selection (Regular accounts only; Admin registration blocked)
                    Text(
                      'Select Your Role',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Row(
                        children: [
                          _RoleSelectCard(
                            title: 'Customer',
                            icon: Icons.person_outline_rounded,
                            isSelected: controller.selectedRole.value == AppConstants.roleCustomer,
                            onTap: () => controller.selectedRole.value = AppConstants.roleCustomer,
                          ),
                          const SizedBox(width: 6),
                          _RoleSelectCard(
                            title: 'Buyer',
                            icon: Icons.person_search_rounded,
                            isSelected: controller.selectedRole.value == AppConstants.roleBuyer,
                            onTap: () => controller.selectedRole.value = AppConstants.roleBuyer,
                          ),
                          const SizedBox(width: 6),
                          _RoleSelectCard(
                            title: 'Seller',
                            icon: Icons.home_work_rounded,
                            isSelected: controller.selectedRole.value == AppConstants.roleSeller,
                            onTap: () => controller.selectedRole.value = AppConstants.roleSeller,
                          ),
                          const SizedBox(width: 6),
                          _RoleSelectCard(
                            title: 'Agent',
                            icon: Icons.business_center_rounded,
                            isSelected: controller.selectedRole.value == AppConstants.roleAgent,
                            onTap: () => controller.selectedRole.value = AppConstants.roleAgent,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Full Name
                    CustomTextField(
                      controller: controller.regNameController,
                      label: 'Full Name',
                      hint: 'e.g. Rahim Chowdhury',
                      prefixIcon: Icons.badge_outlined,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Username
                    CustomTextField(
                      controller: controller.regUsernameController,
                      label: 'Username',
                      hint: 'e.g. rahim_c',
                      prefixIcon: Icons.alternate_email_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please choose a username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Email Address
                    CustomTextField(
                      controller: controller.regEmailController,
                      label: 'Email Address',
                      hint: 'e.g. rahim@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!GetUtils.isEmail(val.trim())) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Phone Number
                    CustomTextField(
                      controller: controller.regPhoneController,
                      label: 'Phone Number',
                      hint: '+880 1711 000000',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Password
                    CustomTextField(
                      controller: controller.regPasswordController,
                      label: 'Password',
                      hint: 'Minimum 6 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please choose a password';
                        }
                        if (val.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Conditional Agent Fields
                    Obx(() {
                      if (controller.selectedRole.value == AppConstants.roleAgent) {
                        return Container(
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: accent.withAlpha(60)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.verified_user_outlined, size: 16, color: accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Agent Professional Details',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              CustomTextField(
                                controller: controller.regCompanyController,
                                label: 'Agency / Brokerage Name',
                                hint: 'e.g. Apex Prime Realty',
                                prefixIcon: Icons.business_outlined,
                              ),
                              const SizedBox(height: 10),
                              CustomTextField(
                                controller: controller.regLicenseController,
                                label: 'Real Estate License / Registration #',
                                hint: 'e.g. RAJUK-RE-2024-102',
                                prefixIcon: Icons.card_membership_outlined,
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    // Agree to terms & Privacy Policy
                    Obx(
                      () => Row(
                        children: [
                          Checkbox(
                            value: controller.agreeToTerms.value,
                            activeColor: AppColors.accent,
                            onChanged: (val) => controller.agreeToTerms.value = val ?? false,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Get.toNamed(Routes.privacyPolicy),
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary(context)),
                                  children: [
                                    const TextSpan(text: 'I agree to the Terms of Service & '),
                                    TextSpan(
                                      text: 'Privacy Policy',
                                      style: TextStyle(
                                        color: accent,
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Submit Button
                    Obx(
                      () => CustomButton(
                        text: 'Register Account',
                        isLoading: controller.isLoading.value,
                        onPressed: controller.register,
                        icon: Icons.person_add_rounded,
                        height: 50,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Already have account
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(color: AppColors.textSecondary(context)),
                        ),
                        GestureDetector(
                          onTap: () => Get.offNamed(Routes.login),
                          child: Text(
                            'Sign In',
                            style: TextStyle(fontWeight: FontWeight.w700, color: accent),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSelectCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleSelectCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? accent.withAlpha(25) : AppColors.subtleBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? accent : AppColors.border(context),
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? accent : AppColors.textSecondary(context),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? accent : AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
