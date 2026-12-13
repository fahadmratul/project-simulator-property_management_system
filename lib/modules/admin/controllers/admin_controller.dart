import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/property_model.dart';
import '../../../data/models/complaint_model.dart';
import '../../../data/models/audit_log_model.dart';
import '../../../data/models/verification_request_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/verification_repository.dart';

class AdminController extends GetxController {
  final AuthRepository authRepo = Get.find<AuthRepository>();
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final DocumentRepository documentRepo = Get.find<DocumentRepository>();
  final AdminRepository adminRepo = Get.find<AdminRepository>();
  final VerificationRepository verificationRepo = Get.find<VerificationRepository>();

  // 0: Users & Verification, 1: Properties Moderation, 2: Reports, 3: Audit Logs
  final currentTab = 0.obs;

  // User search & verification filter
  final userSearchController = TextEditingController();
  final userSearchQuery = ''.obs;
  final verificationFilter = 'All'.obs; // All, Pending, Verified, Not Verified, Rejected

  // Property search/filter in Admin Moderation tab
  final propertyFilter = 'All'.obs; // All, Pending, Flat, Land

  // Feedback controller for Verification / Report review dialogs
  final feedbackController = TextEditingController();

  bool get isAuthorizedAdmin => authRepo.isAdmin;

  List<UserModel> get filteredUsers {
    final q = userSearchQuery.value.trim().toLowerCase();
    return authRepo.allUsers.where((u) {
      final matchesSearch = q.isEmpty ||
          u.username.toLowerCase().contains(q) ||
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);

      final matchesFilter = verificationFilter.value == 'All' ||
          u.verificationStatus.toLowerCase() == verificationFilter.value.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();
  }

  List<VerificationRequestModel> get pendingVerificationRequests =>
      verificationRepo.requests.where((r) => r.isPending).toList();

  List<VerificationRequestModel> getRequestsForUser(String userId) =>
      verificationRepo.getRequestsForUser(userId);

  List<PropertyModel> get pendingProperties =>
      propertyRepo.properties.where((p) => p.status == 'Pending').toList();

  List<PropertyModel> get moderatedProperties {
    switch (propertyFilter.value) {
      case 'Pending':
        return propertyRepo.properties.where((p) => p.status == 'Pending').toList();
      case 'Flat':
        return propertyRepo.properties.where((p) => p.isFlat).toList();
      case 'Land':
        return propertyRepo.properties.where((p) => p.isLand).toList();
      case 'All':
      default:
        return propertyRepo.properties.toList();
    }
  }

  List<ComplaintModel> get complaints => adminRepo.complaints;
  List<AuditLogModel> get auditLogs => adminRepo.auditLogs;

  Future<void> updateUserRole(String userId, String newRole) async {
    try {
      await authRepo.adminUpdateUserRole(userId, newRole);
      final user = authRepo.allUsers.firstWhereOrNull((u) => u.id == userId);
      if (user != null && authRepo.currentUser.value != null) {
        adminRepo.addAuditLog(
          'Role Updated',
          'Updated role of ${user.name} (@${user.username}) to $newRole',
          authRepo.currentUser.value!,
        );
      }
      Get.snackbar('Role Updated', 'User role changed to $newRole.');
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> approveUserVerification(String userId, {String? requestId, String? feedback}) async {
    try {
      if (requestId != null) {
        await verificationRepo.approveRequest(requestId, feedback: feedback);
      } else {
        await authRepo.setUserVerificationStatus(userId, AppConstants.verificationVerified);
        if (authRepo.currentUser.value != null) {
          adminRepo.addAuditLog('User Verified', 'Approved verification for user $userId', authRepo.currentUser.value!);
        }
      }
      Get.snackbar(
        'User Verified',
        'User verification approved. Verified Badge is now active.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> rejectUserVerification(String userId, {String? requestId, String? reason}) async {
    try {
      if (requestId != null) {
        await verificationRepo.rejectRequest(requestId, reason: reason);
      } else {
        await authRepo.setUserVerificationStatus(
          userId,
          AppConstants.verificationRejected,
          rejectionReason: reason,
        );
        if (authRepo.currentUser.value != null) {
          adminRepo.addAuditLog('User Verification Rejected', 'Rejected verification for user $userId', authRepo.currentUser.value!);
        }
      }
      Get.snackbar(
        'Verification Rejected',
        'User verification request has been rejected.',
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  void approveProperty(String id) {
    try {
      authRepo.requireAdmin();
      propertyRepo.updatePropertyStatus(id, 'Available');
      adminRepo.addAuditLog('Listing Approved', 'Approved listing ID $id', authRepo.currentUser.value!);
      Get.snackbar('Listing Approved', 'Property is now live on marketplace.', backgroundColor: Colors.green.shade700, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  void rejectProperty(String id) {
    try {
      authRepo.requireAdmin();
      propertyRepo.updatePropertyStatus(id, 'Rejected');
      adminRepo.addAuditLog('Listing Rejected', 'Rejected listing ID $id', authRepo.currentUser.value!);
      Get.snackbar('Listing Rejected', 'Property status marked as Rejected.');
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> removePropertyListing(PropertyModel prop) async {
    try {
      await propertyRepo.adminRemoveProperty(prop.id);
      if (authRepo.currentUser.value != null) {
        adminRepo.addAuditLog(
          'Admin Removed Property',
          'Removed ${prop.propertyType} ${prop.id} (${prop.title}) owned by ${prop.sellerName}.',
          authRepo.currentUser.value!,
        );
      }
      Get.snackbar(
        'Property Removed',
        '${prop.title} has been removed from listings, search, and wishlists.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> updateReportStatus(String id, String newStatus, {String? feedback}) async {
    try {
      await adminRepo.updateComplaintStatus(id, newStatus, resolution: feedback);
      if (authRepo.currentUser.value != null) {
        adminRepo.addAuditLog(
          'Report Updated',
          'Report $id marked as $newStatus.',
          authRepo.currentUser.value!,
        );
      }
      Get.snackbar(
        'Report Updated',
        'Report status set to $newStatus.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Unauthorized', e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  void onClose() {
    userSearchController.dispose();
    feedbackController.dispose();
    super.onClose();
  }
}
