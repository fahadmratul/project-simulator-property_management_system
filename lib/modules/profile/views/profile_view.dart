import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  void _showEditProfileDialog(BuildContext context) {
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
                  Text('Edit Profile Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                ],
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: controller.nameController,
                label: 'Full Name',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.phoneController,
                label: 'Phone Number',
              ),
              if (controller.user?.isAgent ?? false) ...[
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller.companyController,
                  label: 'Brokerage / Agency',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller.licenseController,
                  label: 'License #',
                ),
              ],
              const SizedBox(height: 20),
              CustomButton(
                text: 'Save Changes',
                onPressed: controller.updateProfile,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(Routes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final user = controller.user;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Avatar & Badges Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Column(
                    children: [
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 44,
                              backgroundColor: accent.withAlpha(30),
                              backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                              child: user.avatarUrl == null
                                  ? Text(user.name[0], style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: accent))
                                  : null,
                            ),
                            if (user.isVerified)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: AppColors.cardBg(context), shape: BoxShape.circle),
                                  child: const Icon(Icons.verified_rounded, size: 22, color: AppColors.verified),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(user.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context))),
                          if (user.isVerified) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_rounded, size: 18, color: AppColors.verified),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('@${user.username} • ${user.email}', style: TextStyle(color: AppColors.textSecondary(context), fontSize: 13)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          RoleBadge(role: user.role),
                          StatusBadge(status: user.verificationStatus),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit Details'),
                            onPressed: () => _showEditProfileDialog(context),
                          ),
                          if (!user.isVerified && !user.isAdmin)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.verified_user_outlined, size: 16),
                              label: Text(
                                user.verificationStatus == AppConstants.verificationPending
                                    ? 'Verification Pending'
                                    : 'Request Verification',
                              ),
                              onPressed: () => Get.toNamed(Routes.requestVerification),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Statistics Strip
                Row(
                  children: [
                    _StatBox(label: 'My Listings', value: '${controller.myPropertiesCount}', icon: Icons.inventory_2_outlined),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Favorites', value: '${controller.myFavoritesCount}', icon: Icons.favorite_border_rounded),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Requirements', value: '${controller.myRequirementsCount}', icon: Icons.manage_search_rounded),
                  ],
                ),
                const SizedBox(height: 20),

                // Regular Role Switcher (Admin switching strictly excluded)
                if (!user.isAdmin) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.swap_horiz_rounded, color: accent, size: 20),
                            const SizedBox(width: 8),
                            Text('Active Role Switcher', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary(context))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Switch between regular marketplace roles:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                        const SizedBox(height: 12),
                        Row(
                          children: AppConstants.regularRoles.map((r) {
                            final isSel = user.role.toLowerCase() == r.toLowerCase();
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: ElevatedButton(
                                  onPressed: () => controller.switchRole(r),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isSel ? AppColors.accent : AppColors.subtleBg(context),
                                    foregroundColor: isSel ? Colors.white : AppColors.textPrimary(context),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: Text(r, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Profile Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Column(
                    children: [
                      _ProfileRow(label: 'Username', value: '@${user.username}'),
                      const Divider(),
                      _ProfileRow(label: 'Phone Number', value: user.phone),
                      const Divider(),
                      _ProfileRow(label: 'Member Since', value: DateFormatter.formatDate(user.createdAt)),
                      if (user.companyName != null) ...[
                        const Divider(),
                        _ProfileRow(label: 'Agency', value: user.companyName!),
                      ],
                      if (user.licenseNumber != null) ...[
                        const Divider(),
                        _ProfileRow(label: 'License #', value: user.licenseNumber!),
                      ],
                    ],
                  ),
                ),

                // My Submitted Property Reports (shows Admin feedback)
                if (controller.mySubmittedReports.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('My Property Reports', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 8),
                  ...controller.mySubmittedReports.map(
                    (rpt) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    rpt.propertyTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary(context)),
                                  ),
                                ),
                                StatusBadge(status: rpt.status, compact: true),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('Reason: ${rpt.reason}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                            if (rpt.resolutionNotes != null && rpt.resolutionNotes!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Admin Response: ${rpt.resolutionNotes}',
                                style: TextStyle(fontSize: 12, color: accent, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // Logout
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout_rounded, color: Colors.red),
                    label: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                    onPressed: controller.logout,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.accentAdaptive(context)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary(context))),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary(context))),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: AppColors.textSecondary(context))),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
        ],
      ),
    );
  }
}
