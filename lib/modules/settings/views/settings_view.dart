import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  void _showChangePasswordDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                ],
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: controller.currentPasswordController,
                label: 'Current Password',
                obscureText: true,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.newPasswordController,
                label: 'New Password',
                obscureText: true,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.confirmPasswordController,
                label: 'Confirm New Password',
                obscureText: true,
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Update Password',
                onPressed: controller.changePassword,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Reset / Forgot Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Send a secure password reset email via the authentication system.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: controller.resetEmailController,
                label: 'Registered Email Address',
                hint: 'name@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Send Reset Link',
                icon: Icons.send_rounded,
                onPressed: controller.sendResetPassword,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSupabaseConfigDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Supabase Backend Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Connect to your Supabase PostgreSQL database and Storage bucket by providing project keys from your Supabase dashboard:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: controller.supabaseUrlController,
                label: 'Project URL',
                hint: 'https://xxxx.supabase.co',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.supabaseAnonKeyController,
                label: 'Publishable / Anon API Key',
                hint: 'eyJhbGciOi...',
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              Obx(
                () => CustomButton(
                  text: 'Connect & Save Config',
                  isLoading: controller.isConnectingSupabase.value,
                  onPressed: controller.saveSupabaseSettings,
                  height: 48,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete / Deactivate Account'),
        content: const Text(
          'Are you sure you want to request account deactivation? All your listings, requirements, and saved favorites will be removed.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: controller.requestAccountDeletion,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Identity & Verification Appeal Section
            Obx(() {
              final user = controller.authRepo.currentUser.value;
              if (user == null || user.isAdmin) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'Identity & Account Verification'),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: accent.withAlpha(25), shape: BoxShape.circle),
                        child: Icon(Icons.verified_user_outlined, color: accent),
                      ),
                      title: const Text('Request Verification', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: const Text('Submit NID or license documents for a Verified Badge', style: TextStyle(fontSize: 12)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBadge(status: user.verificationStatus, compact: true),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      onTap: () => Get.toNamed(Routes.requestVerification),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            }),

            // Appearance Theme Section
            const _SectionHeader(title: 'Appearance & Theme'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Obx(
                () => Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Light Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Crisp slate & ocean blue palette', style: TextStyle(fontSize: 12)),
                      value: 'light',
                      groupValue: controller.themeMode.value,
                      onChanged: (v) => controller.setTheme('light'),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('Dark Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('High contrast dark theme for low light', style: TextStyle(fontSize: 12)),
                      value: 'dark',
                      groupValue: controller.themeMode.value,
                      onChanged: (v) => controller.setTheme('dark'),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('System Default', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: 'system',
                      groupValue: controller.themeMode.value,
                      onChanged: (v) => controller.setTheme('system'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Security, Password & Privacy Section
            const _SectionHeader(title: 'Password, Security & Privacy'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.password_rounded, color: accent),
                    title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Update your current password', style: TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.lock_reset_rounded, color: accent),
                    title: const Text('Reset / Forgot Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Send a password reset link to your email', style: TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showResetPasswordDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.privacy_tip_outlined, color: accent),
                    title: const Text('Privacy Policy', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Read how data, documents, and access are protected', style: TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Get.toNamed(Routes.privacyPolicy),
                  ),
                  const Divider(height: 1),
                  Obx(
                    () => SwitchListTile(
                      title: const Text('Two-Factor Authentication (2FA)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: controller.twoFactorAuth.value,
                      onChanged: (v) => controller.twoFactorAuth.value = v,
                    ),
                  ),
                  const Divider(height: 1),
                  Obx(
                    () => SwitchListTile(
                      title: const Text('Hide Phone on Public Listings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Buyers contact via in-app message first', style: TextStyle(fontSize: 12)),
                      value: controller.hidePhone.value,
                      onChanged: (v) => controller.hidePhone.value = v,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notifications Section
            const _SectionHeader(title: 'Notifications & Alerts'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Obx(
                () => Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Email Notifications', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: controller.emailAlerts.value,
                      onChanged: (v) => controller.emailAlerts.value = v,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Price Drop Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Instant notification when saved properties change price', style: TextStyle(fontSize: 12)),
                      value: controller.priceDropAlerts.value,
                      onChanged: (v) => controller.priceDropAlerts.value = v,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Requirement Matching Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Alert when a new flat or land matches your criteria', style: TextStyle(fontSize: 12)),
                      value: controller.matchAlerts.value,
                      onChanged: (v) => controller.matchAlerts.value = v,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Backend / Supabase Configuration
            const _SectionHeader(title: 'Backend Integration (Supabase)'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.teal.withAlpha(25), shape: BoxShape.circle),
                  child: const Icon(Icons.cloud_sync_rounded, color: Colors.teal),
                ),
                title: const Text('Supabase Project Settings', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: const Text('Configure Project URL & Anon Key for real database sync', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showSupabaseConfigDialog(context),
              ),
            ),
            const SizedBox(height: 20),

            // Danger Zone
            const _SectionHeader(title: 'Account Actions'),
            Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.red.withAlpha(110)),
              ),
              child: ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                title: const Text('Deactivate or Delete Account', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red, fontSize: 14)),
                subtitle: const Text('Permanent deletion of profile and listings', style: TextStyle(fontSize: 11)),
                onTap: () => _showDeleteAccountDialog(context),
              ),
            ),
            const SizedBox(height: 32),

            // About App
            Center(
              child: Column(
                children: [
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textSecondary(context)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Built with Flutter, GetX & Supabase',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: AppColors.textSecondary(context),
        ),
      ),
    );
  }
}
