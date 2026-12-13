import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';

class AdminLoginView extends GetView<AuthController> {
  const AdminLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrator Portal'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: controller.adminLoginFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 46,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Authorized Admin Sign-In',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Restricted access. Only explicitly authorized administrator accounts may proceed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Security Notice Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withAlpha(60)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.security_rounded, color: Colors.redAccent, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Regular users cannot switch to or access Admin controls. All administrative actions are audited.',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Demo Admin Quick Fill for Verification
                    Align(
                      alignment: Alignment.centerRight,
                      child: ActionChip(
                        avatar: const Icon(Icons.key_rounded, size: 14, color: Colors.redAccent),
                        label: const Text('Fill Authorized Demo Admin', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        onPressed: controller.fillDemoAdmin,
                      ),
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: controller.adminEmailController,
                      label: 'Administrator Email or Username',
                      hint: 'admin@pms.com',
                      prefixIcon: Icons.badge_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter administrator email or username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    Obx(
                      () => CustomTextField(
                        controller: controller.adminPasswordController,
                        label: 'Administrator Passcode',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: controller.isAdminPasswordHidden.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isAdminPasswordHidden.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.textSecondary(context),
                          ),
                          onPressed: controller.toggleAdminPasswordVisibility,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Enter administrator passcode';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    Obx(
                      () => CustomButton(
                        text: 'Authenticate as Administrator',
                        color: Colors.red.shade700,
                        isLoading: controller.isAdminLoading.value,
                        onPressed: controller.adminLogin,
                        icon: Icons.verified_user_rounded,
                        height: 50,
                      ),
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
