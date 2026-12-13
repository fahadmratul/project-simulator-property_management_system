import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/verification_repository.dart';

class DashboardController extends GetxController {
  final AuthRepository authRepo = Get.find<AuthRepository>();
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final DocumentRepository documentRepo = Get.find<DocumentRepository>();
  final AdminRepository adminRepo = Get.find<AdminRepository>();
  final VerificationRepository verificationRepo = Get.find<VerificationRepository>();

  final currentNavIndex = 0.obs;

  UserModel? get user => authRepo.currentUser.value;

  // Role getters
  bool get isBuyer => user?.isBuyer ?? true;
  bool get isSeller => user?.isSeller ?? false;
  bool get isAgent => user?.isAgent ?? false;
  bool get isAdmin => user?.isAdmin ?? false;

  // Metrics
  int get favoritesCount => propertyRepo.favoriteIds.length;
  int get availablePropertiesCount => propertyRepo.availableProperties.length;
  int get totalPropertiesCount => propertyRepo.properties.length;
  int get myPropertiesCount {
    if (user == null) return 0;
    return propertyRepo.properties.where((p) => p.sellerId == user!.id).length;
  }

  int get myActivePropertiesCount {
    if (user == null) return 0;
    return propertyRepo.properties.where((p) => p.sellerId == user!.id && p.status == 'Available').length;
  }

  int get myPendingPropertiesCount {
    if (user == null) return 0;
    return propertyRepo.properties.where((p) => p.sellerId == user!.id && p.status == 'Pending').length;
  }

  int get totalViewsOnMyProperties {
    if (user == null) return 0;
    return propertyRepo.properties
        .where((p) => p.sellerId == user!.id)
        .fold(0, (sum, p) => sum + p.viewsCount);
  }

  // Agent metrics
  int get agentAssignedCount {
    if (user == null) return 0;
    return propertyRepo.properties.where((p) => p.assignedAgentId == user!.id).length;
  }

  // Admin metrics
  int get pendingApprovalsCount =>
      propertyRepo.properties.where((p) => p.status == 'Pending').length;
  int get pendingVerificationsCount =>
      verificationRepo.requests.where((r) => r.isPending).length;
  int get totalUsersCount => authRepo.allUsers.length;
  int get openComplaintsCount =>
      adminRepo.complaints.where((c) => c.status == 'Pending' || c.status == 'Under Review').length;

  List<PropertyModel> get recentProperties =>
      propertyRepo.availableProperties.take(4).toList();

  List<PropertyModel> get mySellerProperties {
    if (user == null) return [];
    return propertyRepo.properties.where((p) => p.sellerId == user!.id).toList();
  }

  List<PropertyModel> get agentProperties {
    if (user == null) return [];
    return propertyRepo.properties.where((p) => p.assignedAgentId == user!.id).toList();
  }

  List<PropertyModel> get pendingApprovalProperties =>
      propertyRepo.properties.where((p) => p.status == 'Pending').toList();

  Future<void> switchRole(String role) async {
    try {
      await authRepo.switchRole(role);
      Get.snackbar(
        'Role Switched',
        'You are now operating as $role',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Access Denied',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  void approveProperty(String id) {
    try {
      authRepo.requireAdmin();
      propertyRepo.updatePropertyStatus(id, 'Available');
      if (user != null) {
        adminRepo.addAuditLog('Approved Listing', 'Approved listing ID $id', user!);
      }
      Get.snackbar('Approved', 'Listing has been verified and published.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Access Denied', e.toString().replaceAll('Exception: ', ''));
    }
  }

  void rejectProperty(String id) {
    try {
      authRepo.requireAdmin();
      propertyRepo.updatePropertyStatus(id, 'Rejected');
      if (user != null) {
        adminRepo.addAuditLog('Rejected Listing', 'Rejected listing ID $id', user!);
      }
      Get.snackbar('Rejected', 'Listing status updated to Rejected.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Access Denied', e.toString().replaceAll('Exception: ', ''));
    }
  }
}
