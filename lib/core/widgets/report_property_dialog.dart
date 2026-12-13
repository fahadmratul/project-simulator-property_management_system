import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/complaint_model.dart';
import '../../data/models/property_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

class ReportPropertyDialog {
  static void show(BuildContext context, PropertyModel property) {
    final authRepo = Get.find<AuthRepository>();
    final adminRepo = Get.find<AdminRepository>();
    final user = authRepo.currentUser.value;

    if (user == null) {
      Get.snackbar('Sign In Required', 'Please sign in to report a property.');
      return;
    }

    String selectedReason = AppConstants.reportReasons.first;
    final commentController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.flag_rounded, color: AppColors.danger),
                              const SizedBox(width: 8),
                              Text(
                                'Report Property',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary(ctx),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Get.back(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Listing: ${property.title} (${property.id})',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary(ctx),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Reason for Reporting',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary(ctx),
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedReason,
                        isExpanded: true,
                        dropdownColor: AppColors.cardBg(ctx),
                        items: AppConstants.reportReasons
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r, style: const TextStyle(fontSize: 13)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => selectedReason = val);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: commentController,
                        label: 'Issue Description / Comments',
                        hint: 'Explain what is wrong or misleading about this listing...',
                        maxLines: 4,
                        validator: (val) {
                          if (val == null || val.trim().length < 5) {
                            return 'Please provide details about the issue (at least 5 characters).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: 'Submit Report to Admin',
                        color: AppColors.danger,
                        icon: Icons.send_rounded,
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final report = ComplaintModel(
                            id: 'RPT-${DateTime.now().millisecondsSinceEpoch % 100000}',
                            propertyId: property.id,
                            propertyTitle: property.title,
                            submittedByUserId: user.id,
                            submittedByUserName: user.name,
                            submittedByRole: user.role,
                            reason: selectedReason,
                            subject: selectedReason,
                            description: commentController.text.trim(),
                            status: AppConstants.reportPending,
                            createdAt: DateTime.now(),
                          );
                          await adminRepo.submitComplaint(report);
                          adminRepo.addAuditLog(
                            'Property Reported',
                            'User ${user.name} reported ${property.id} ($selectedReason).',
                            user,
                          );
                          Get.back();
                          Get.snackbar(
                            'Report Submitted',
                            'Thank you. Administrators will review your report.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green.shade700,
                            colorText: Colors.white,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
