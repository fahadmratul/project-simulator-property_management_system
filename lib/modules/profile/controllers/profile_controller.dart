import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/complaint_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../app/routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthRepository authRepo = Get.find<AuthRepository>();
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AdminRepository adminRepo = Get.find<AdminRepository>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final companyController = TextEditingController();
  final licenseController = TextEditingController();

  UserModel? get user => authRepo.currentUser.value;

  @override
  void onInit() {
    super.onInit();
    _loadUserFields();
  }

  void _loadUserFields() {
    final u = user;
    if (u != null) {
      nameController.text = u.name;
      phoneController.text = u.phone;
      companyController.text = u.companyName ?? '';
      licenseController.text = u.licenseNumber ?? '';
    }
  }

  int get myPropertiesCount {
    if (user == null) return 0;
    return propertyRepo.properties.where((p) => p.sellerId == user!.id).length;
  }

  int get myFavoritesCount => propertyRepo.favoriteIds.length;
  int get myRequirementsCount => propertyRepo.requirements.length;

  List<ComplaintModel> get mySubmittedReports {
    if (user == null) return [];
    return adminRepo.complaints.where((c) => c.submittedByUserId == user!.id).toList();
  }

  Future<void> switchRole(String role) async {
    try {
      await authRepo.switchRole(role);
      _loadUserFields();
      update();
      Get.snackbar('Role Switched', 'Active account role changed to $role.');
    } catch (e) {
      Get.snackbar(
        'Access Denied',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  Future<void> updateProfile() async {
    await authRepo.updateProfile(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      companyName: companyController.text.trim().isNotEmpty ? companyController.text.trim() : null,
      licenseNumber: licenseController.text.trim().isNotEmpty ? licenseController.text.trim() : null,
    );
    Get.back();
    Get.snackbar('Profile Updated', 'Your profile details have been saved.');
  }

  Future<void> logout() async {
    await authRepo.logout();
    Get.offAllNamed(Routes.login);
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    companyController.dispose();
    licenseController.dispose();
    super.onClose();
  }
}
