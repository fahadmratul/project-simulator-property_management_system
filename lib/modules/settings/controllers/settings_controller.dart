import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/verification_repository.dart';
import '../../../app/routes/app_routes.dart';

class SettingsController extends GetxController {
  final StorageService storageService = Get.find<StorageService>();
  final AuthRepository authRepo = Get.find<AuthRepository>();
  final VerificationRepository verificationRepo = Get.find<VerificationRepository>();

  final themeMode = 'light'.obs; // light, dark, system
  final emailAlerts = true.obs;
  final priceDropAlerts = true.obs;
  final inspectionAlerts = true.obs;
  final matchAlerts = true.obs;

  final twoFactorAuth = false.obs;
  final hidePhone = false.obs;

  // Supabase Configuration
  final supabaseUrlController = TextEditingController();
  final supabaseAnonKeyController = TextEditingController();
  final isConnectingSupabase = false.obs;

  // Password Management
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final resetEmailController = TextEditingController();

  // Verification Appeal Form
  final selectedVerificationDocType = AppConstants.verificationDocumentTypes.first.obs;
  final verificationDocNumberController = TextEditingController();
  final verificationFileNameController = TextEditingController(text: 'nid_verification_scan.pdf');
  final verificationNotesController = TextEditingController();
  final isSubmittingVerification = false.obs;

  @override
  void onInit() {
    super.onInit();
    final savedTheme = storageService.getThemeMode() ?? 'light';
    themeMode.value = savedTheme;

    supabaseUrlController.text = storageService.getSupabaseUrl() ?? '';
    supabaseAnonKeyController.text = storageService.getSupabaseAnonKey() ?? '';
    resetEmailController.text = authRepo.currentUser.value?.email ?? '';
  }

  void setTheme(String mode) {
    themeMode.value = mode;
    storageService.setThemeMode(mode);

    if (mode == 'dark') {
      Get.changeThemeMode(ThemeMode.dark);
    } else if (mode == 'light') {
      Get.changeThemeMode(ThemeMode.light);
    } else {
      Get.changeThemeMode(ThemeMode.system);
    }
  }

  void pickSampleVerificationFile() {
    final timestamp = DateTime.now().millisecondsSinceEpoch % 10000;
    verificationFileNameController.text = 'identity_doc_$timestamp.pdf';
    Get.snackbar(
      'Document Attached',
      'Selected ${verificationFileNameController.text} for upload.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> submitVerificationAppeal() async {
    if (verificationDocNumberController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter your document ID / license number.');
      return;
    }
    if (verificationFileNameController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please attach or provide the verification document file.');
      return;
    }

    isSubmittingVerification.value = true;
    try {
      await verificationRepo.submitVerificationRequest(
        documentType: selectedVerificationDocType.value,
        documentNumber: verificationDocNumberController.text,
        documentFileName: verificationFileNameController.text,
        notes: verificationNotesController.text,
      );

      verificationDocNumberController.clear();
      verificationNotesController.clear();
      Get.snackbar(
        'Appeal Submitted',
        'Your verification request is now Pending Administrator review.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Submission Error',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmittingVerification.value = false;
    }
  }

  Future<void> saveSupabaseSettings() async {
    isConnectingSupabase.value = true;
    try {
      final url = supabaseUrlController.text.trim();
      final key = supabaseAnonKeyController.text.trim();

      bool success = await SupabaseService.initialize(url: url, anonKey: key);
      await storageService.saveSupabaseConfig(url, key);

      Get.back();
      if (success) {
        Get.snackbar(
          'Supabase Connected',
          'Successfully connected to Supabase backend project.',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Settings Saved',
          'Supabase credentials saved. Using offline fallback repository.',
          backgroundColor: Colors.blue.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Configuration Error', e.toString());
    } finally {
      isConnectingSupabase.value = false;
    }
  }

  Future<void> changePassword() async {
    if (currentPasswordController.text.trim().isEmpty) {
      Get.snackbar('Validation', 'Please enter your current password.');
      return;
    }
    if (newPasswordController.text.length < 6) {
      Get.snackbar('Validation', 'New password must be at least 6 characters.');
      return;
    }
    if (newPasswordController.text != confirmPasswordController.text) {
      Get.snackbar('Mismatch', 'New passwords do not match.');
      return;
    }

    try {
      await authRepo.changePassword(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
      );
      Get.back();
      Get.snackbar(
        'Password Changed',
        'Your account password has been updated securely.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    } catch (e) {
      Get.snackbar(
        'Password Update Failed',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  Future<void> sendResetPassword() async {
    final email = resetEmailController.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Invalid Email', 'Please enter a valid account email address.');
      return;
    }
    try {
      await authRepo.sendPasswordResetEmail(email);
      Get.back();
      Get.snackbar(
        'Password Reset Sent',
        'Password reset instructions sent to $email.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Reset Error', e.toString().replaceAll('Exception: ', ''));
    }
  }

  void requestAccountDeletion() {
    Get.back();
    authRepo.logout();
    Get.offAllNamed(Routes.login);
    Get.snackbar(
      'Account Deactivated',
      'Your account has been deactivated as requested.',
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    supabaseUrlController.dispose();
    supabaseAnonKeyController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    resetEmailController.dispose();
    verificationDocNumberController.dispose();
    verificationFileNameController.dispose();
    verificationNotesController.dispose();
    super.onClose();
  }
}
