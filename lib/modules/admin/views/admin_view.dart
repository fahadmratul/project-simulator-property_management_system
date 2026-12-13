import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/property_model.dart';
import '../../../data/models/complaint_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/app_routes.dart';

class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!controller.isAuthorizedAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.gpp_bad_rounded, size: 64, color: AppColors.danger),
                const SizedBox(height: 16),
                Text(
                  'Administrator Authorization Required',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(context)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Regular users cannot access the Admin Dashboard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary(context)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Management Desk'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Admin Module Navigation Tab Bar
            Container(
              color: AppColors.surfaceBg(context),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Obx(
                () => Row(
                  children: [
                    _AdminTab(
                      label: 'Users (${controller.authRepo.allUsers.length})',
                      isSelected: controller.currentTab.value == 0,
                      onTap: () => controller.currentTab.value = 0,
                    ),
                    const SizedBox(width: 6),
                    _AdminTab(
                      label: 'Listings (${controller.propertyRepo.properties.length})',
                      isSelected: controller.currentTab.value == 1,
                      onTap: () => controller.currentTab.value = 1,
                    ),
                    const SizedBox(width: 6),
                    _AdminTab(
                      label: 'Reports (${controller.complaints.length})',
                      isSelected: controller.currentTab.value == 2,
                      onTap: () => controller.currentTab.value = 2,
                    ),
                    const SizedBox(width: 6),
                    _AdminTab(
                      label: 'Audit Log',
                      isSelected: controller.currentTab.value == 3,
                      onTap: () => controller.currentTab.value = 3,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),

            // Tab Content
            Expanded(
              child: Obx(() {
                switch (controller.currentTab.value) {
                  case 0:
                    return _UsersAndVerificationTab(controller: controller);
                  case 1:
                    return _PropertiesModerationTab(controller: controller);
                  case 2:
                    return _ReportsTab(controller: controller);
                  case 3:
                  default:
                    return _AuditLogTab(controller: controller);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _AdminTab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.subtleBg(context),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}

// 1. Users Search & Verification Review Tab
class _UsersAndVerificationTab extends StatelessWidget {
  final AdminController controller;

  const _UsersAndVerificationTab({required this.controller});

  void _showRoleDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Role for ${user.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.regularRoles.map((r) {
            return ListTile(
              title: Text(r),
              trailing: user.role == r ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                Get.back();
                controller.updateUserRole(user.id, r);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showVerificationDocsSheet(BuildContext context, UserModel user) {
    final requests = controller.getRequestsForUser(user.id);
    final latestReq = requests.isNotEmpty ? requests.first : null;
    controller.feedbackController.text = latestReq?.adminFeedback ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Verification Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(ctx))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('${user.name} (@${user.username})', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary(ctx))),
                  const SizedBox(width: 8),
                  StatusBadge(status: user.verificationStatus, compact: true),
                ],
              ),
              Text('${user.email} • ${user.role}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(ctx))),
              const SizedBox(height: 16),

              if (latestReq != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.subtleBg(ctx),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border(ctx)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.description_outlined, color: AppColors.accent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              latestReq.documentType,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(ctx)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Document ID #: ${latestReq.documentNumber}', style: TextStyle(fontSize: 13, color: AppColors.textPrimary(ctx))),
                      Text('Submitted File: ${latestReq.documentFileName}', style: TextStyle(fontSize: 12, color: AppColors.accentAdaptive(ctx))),
                      Text('Storage Path: ${latestReq.documentUrl}', style: TextStyle(fontSize: 11, color: AppColors.textMuted(ctx))),
                      if (latestReq.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('User Notes: ${latestReq.notes}', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textSecondary(ctx))),
                      ],
                      const SizedBox(height: 4),
                      Text('Submitted: ${DateFormatter.formatDateTime(latestReq.submittedAt)}', style: TextStyle(fontSize: 11, color: AppColors.textMuted(ctx))),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.subtleBg(ctx),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'No verification documents submitted by this user yet.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary(ctx)),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              CustomTextField(
                controller: controller.feedbackController,
                label: 'Admin Feedback / Rejection Reason',
                hint: 'Optional approval note or reason for rejection',
                maxLines: 2,
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_outlined, size: 18, color: AppColors.danger),
                      label: const Text('Reject', style: TextStyle(color: AppColors.danger)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
                      onPressed: () {
                        Get.back();
                        controller.rejectUserVerification(
                          user.id,
                          requestId: latestReq?.id,
                          reason: controller.feedbackController.text,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Approve',
                      color: AppColors.verified,
                      icon: Icons.verified_rounded,
                      onPressed: () {
                        Get.back();
                        controller.approveUserVerification(
                          user.id,
                          requestId: latestReq?.id,
                          feedback: controller.feedbackController.text,
                        );
                      },
                    ),
                  ),
                ],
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

    return Column(
      children: [
        // Username Search Bar & Verification Filter
        Container(
          color: AppColors.surfaceBg(context),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: [
              TextField(
                controller: controller.userSearchController,
                onChanged: (val) => controller.userSearchQuery.value = val,
                decoration: InputDecoration(
                  hintText: 'Search users by username, name, or email...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: Obx(
                    () => controller.userSearchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              controller.userSearchController.clear();
                              controller.userSearchQuery.value = '';
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All',
                    AppConstants.verificationPending,
                    AppConstants.verificationVerified,
                    AppConstants.verificationNotVerified,
                    AppConstants.verificationRejected,
                  ].map((status) {
                    return Obx(
                      () => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(status, style: const TextStyle(fontSize: 11)),
                          selected: controller.verificationFilter.value == status,
                          onSelected: (_) => controller.verificationFilter.value = status,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Users List
        Expanded(
          child: Obx(() {
            final list = controller.filteredUsers;
            if (list.isEmpty) {
              return Center(
                child: Text(
                  'No users match your search or verification filter.',
                  style: TextStyle(color: AppColors.textSecondary(context)),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final user = list[index];
                final reqs = controller.getRequestsForUser(user.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: accent.withAlpha(30),
                              backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                              child: user.avatarUrl == null ? Text(user.name[0]) : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          user.name,
                                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (user.isVerified) ...[
                                        const SizedBox(width: 4),
                                        const Icon(Icons.verified_rounded, size: 15, color: AppColors.verified),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    '@${user.username} • ${user.email}',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(status: user.verificationStatus, compact: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                RoleBadge(role: user.role),
                                if (!user.isAdmin) ...[
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () => _showRoleDialog(context, user),
                                    child: Text(
                                      'Change Role',
                                      style: TextStyle(fontSize: 11, color: accent, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (!user.isAdmin)
                              OutlinedButton.icon(
                                icon: Icon(
                                  reqs.isNotEmpty ? Icons.folder_shared_outlined : Icons.verified_user_outlined,
                                  size: 14,
                                ),
                                label: Text(
                                  reqs.isNotEmpty ? 'Review Docs (${reqs.length})' : 'Verify / Reject',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                ),
                                onPressed: () => _showVerificationDocsSheet(context, user),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

// 2. Properties Moderation & Removal Tab
class _PropertiesModerationTab extends StatelessWidget {
  final AdminController controller;

  const _PropertiesModerationTab({required this.controller});

  void _confirmRemoveProperty(BuildContext context, PropertyModel prop) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Property Removal'),
        content: Text(
          'Remove "${prop.title}" (${prop.propertyType}) posted by ${prop.sellerName}? This removes it from public listings, search results, and wishlists.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Get.back();
              controller.removePropertyListing(prop);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Column(
      children: [
        Container(
          color: AppColors.surfaceBg(context),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Flat', 'Land'].map((f) {
                return Obx(
                  () => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f == 'Pending' ? 'Pending (${controller.pendingProperties.length})' : f),
                      selected: controller.propertyFilter.value == f,
                      onSelected: (_) => controller.propertyFilter.value = f,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Obx(() {
            final list = controller.moderatedProperties;
            if (list.isEmpty) {
              return Center(
                child: Text(
                  'No property listings in this category.',
                  style: TextStyle(color: AppColors.textSecondary(context)),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final prop = list[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${prop.id} • ${prop.propertyType}',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent),
                            ),
                            StatusBadge(status: prop.status, compact: true),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(prop.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary(context))),
                        const SizedBox(height: 4),
                        Text('${CurrencyFormatter.format(prop.price)} • ${prop.size} ${prop.sizeUnit}', style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('Location: ${prop.fullLocation}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                        Text('Owner: ${prop.sellerName} (${prop.sellerPhone})', style: TextStyle(fontSize: 11, color: AppColors.textMuted(context))),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Get.toNamed('${Routes.propertyDetails}?id=${prop.id}', arguments: prop),
                              child: const Text('Inspect', style: TextStyle(fontSize: 11)),
                            ),
                            if (prop.status == 'Pending') ...[
                              OutlinedButton(
                                onPressed: () => controller.rejectProperty(prop.id),
                                style: OutlinedButton.styleFrom(foregroundColor: Colors.orange),
                                child: const Text('Reject', style: TextStyle(fontSize: 11)),
                              ),
                              ElevatedButton(
                                onPressed: () => controller.approveProperty(prop.id),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                                child: const Text('Approve', style: TextStyle(fontSize: 11)),
                              ),
                            ],
                            ElevatedButton.icon(
                              icon: const Icon(Icons.delete_outline_rounded, size: 15),
                              label: const Text('Remove', style: TextStyle(fontSize: 11)),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                              onPressed: () => _confirmRemoveProperty(context, prop),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

// 3. Reports & Complaint Management Tab
class _ReportsTab extends StatelessWidget {
  final AdminController controller;

  const _ReportsTab({required this.controller});

  void _showReviewReportSheet(BuildContext context, ComplaintModel report) {
    String selectedStatus = AppConstants.reportStatuses.contains(report.status)
        ? report.status
        : AppConstants.reportPending;
    controller.feedbackController.text = report.resolutionNotes ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Manage Property Report', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary(ctx))),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                  ],
                ),
                Text('Property: ${report.propertyTitle}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accentAdaptive(ctx))),
                const SizedBox(height: 6),
                Text('Reporter Comment: ${report.description}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(ctx))),
                const SizedBox(height: 16),

                Text('Report Status', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(ctx))),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  dropdownColor: AppColors.cardBg(ctx),
                  items: AppConstants.reportStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedStatus = v);
                  },
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: controller.feedbackController,
                  label: 'Feedback / Response to Reporter',
                  hint: 'Write action taken or explanation for the reporter...',
                  maxLines: 3,
                ),
                const SizedBox(height: 20),

                CustomButton(
                  text: 'Save Report Decision',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: () {
                    Get.back();
                    controller.updateReportStatus(
                      report.id,
                      selectedStatus,
                      feedback: controller.feedbackController.text.trim(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Obx(() {
      final list = controller.complaints;
      if (list.isEmpty) {
        return Center(
          child: Text(
            'No active property reports or complaints.',
            style: TextStyle(color: AppColors.textSecondary(context)),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final c = list[index];
          final reportedProp = controller.propertyRepo.getPropertyById(c.propertyId);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          c.reason,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: c.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Property: ${c.propertyTitle} (${c.propertyId})', style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600)),
                  Text(
                    'Reported by: ${c.submittedByUserName} (${c.submittedByRole}) • ${DateFormatter.timeAgo(c.createdAt)}',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                  ),
                  const SizedBox(height: 8),
                  Text(c.description, style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context))),
                  if (c.resolutionNotes != null && c.resolutionNotes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.subtleBg(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Admin Feedback: ${c.resolutionNotes}',
                        style: TextStyle(fontSize: 11, color: accent, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      if (reportedProp != null)
                        OutlinedButton(
                          onPressed: () => Get.toNamed('${Routes.propertyDetails}?id=${reportedProp.id}', arguments: reportedProp),
                          child: const Text('Inspect Property', style: TextStyle(fontSize: 11)),
                        ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.rate_review_outlined, size: 15),
                        label: const Text('Review & Update Status', style: TextStyle(fontSize: 11)),
                        onPressed: () => _showReviewReportSheet(context, c),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}

// 4. Audit Log Tab
class _AuditLogTab extends StatelessWidget {
  final AdminController controller;

  const _AuditLogTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Obx(() => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.auditLogs.length,
          itemBuilder: (context, index) {
            final log = controller.auditLogs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                dense: true,
                leading: Icon(Icons.security_rounded, color: accent),
                title: Text(log.action, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary(context))),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(log.details, style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                    Text(
                      '${log.userName} (${log.userRole}) • ${DateFormatter.formatDateTime(log.timestamp)}',
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted(context)),
                    ),
                  ],
                ),
              ),
            );
          },
        ));
  }
}
