import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../app/theme/app_colors.dart';

class RequestVerificationView extends GetView<SettingsController> {
  const RequestVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Verification'),
      ),
      body: SafeArea(
        child: Obx(() {
          final user = controller.authRepo.currentUser.value;
          if (user == null) {
            return const Center(child: Text('Please sign in first.'));
          }

          final status = user.verificationStatus;
          final latestReq = controller.verificationRepo.getLatestRequestForUser(user.id);
          final canSubmit = status == AppConstants.verificationNotVerified ||
              status == AppConstants.verificationRejected;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Verification Status Banner
                Container(
                  width: double.infinity,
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Verification Status',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                          StatusBadge(status: status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _statusDescription(status),
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      if (status == AppConstants.verificationRejected &&
                          (user.verificationRejectionReason?.isNotEmpty ?? false)) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.danger.withAlpha(70)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Rejection Reason: ${user.verificationRejectionReason}',
                                  style: TextStyle(fontSize: 12, color: AppColors.textPrimary(context)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Latest Submitted Request Summary
                if (latestReq != null) ...[
                  Text(
                    'Latest Verification Submission',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              latestReq.documentType,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                            StatusBadge(status: latestReq.status, compact: true),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Doc #: ${latestReq.documentNumber} • File: ${latestReq.documentFileName}',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Submitted: ${DateFormatter.formatDateTime(latestReq.submittedAt)}',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
                        ),
                        if (latestReq.adminFeedback != null && latestReq.adminFeedback!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Admin Feedback: ${latestReq.adminFeedback}',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: accent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Appeal Submission Form
                if (canSubmit) ...[
                  Text(
                    status == AppConstants.verificationRejected
                        ? 'Re-submit Verification Appeal'
                        : 'Submit Verification Documents',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Documents are stored securely and viewable only by you and authorized Administrators.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Document Type',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: controller.selectedVerificationDocType.value,
                    isExpanded: true,
                    dropdownColor: AppColors.cardBg(context),
                    items: AppConstants.verificationDocumentTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.selectedVerificationDocType.value = v;
                    },
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: controller.verificationDocNumberController,
                    label: 'Document ID / License Number',
                    hint: 'e.g. NID-1994-552019482',
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: controller.verificationFileNameController,
                    label: 'Document File Name (PDF / JPG / PNG)',
                    hint: 'e.g. nid_front_back_scan.pdf',
                    prefixIcon: Icons.attach_file_rounded,
                    suffixIcon: TextButton(
                      onPressed: controller.pickSampleVerificationFile,
                      child: const Text('Attach File', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: controller.verificationNotesController,
                    label: 'Additional Notes for Administrator (Optional)',
                    hint: 'Any context regarding your identity or brokerage license',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Submit Verification Appeal',
                    icon: Icons.verified_user_outlined,
                    isLoading: controller.isSubmittingVerification.value,
                    onPressed: controller.submitVerificationAppeal,
                    height: 50,
                  ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  String _statusDescription(String status) {
    switch (status) {
      case AppConstants.verificationVerified:
        return 'Your account is verified. A Verified Badge is displayed on your profile and activity.';
      case AppConstants.verificationPending:
        return 'Your verification request and documents have been submitted and are awaiting Administrator review.';
      case AppConstants.verificationRejected:
        return 'Your previous verification request was rejected. Review the feedback below and submit updated documents.';
      case AppConstants.verificationNotVerified:
      default:
        return 'Your account is currently not verified. Submit valid identification documents to receive a Verified Badge.';
    }
  }
}
