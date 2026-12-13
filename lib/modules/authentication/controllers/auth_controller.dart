import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/constants/app_constants.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();

  final loginFormKey = GlobalKey<FormState>();
  final adminLoginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();
  final forgotFormKey = GlobalKey<FormState>();

  // Regular Login Controllers
  final emailController = TextEditingController(text: 'buyer@pms.com');
  final passwordController = TextEditingController(text: 'password123');
  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  // Dedicated Admin Login Controllers
  final adminEmailController = TextEditingController();
  final adminPasswordController = TextEditingController();
  final isAdminPasswordHidden = true.obs;
  final isAdminLoading = false.obs;

  // Registration Controllers
  final regNameController = TextEditingController();
  final regUsernameController = TextEditingController();
  final regEmailController = TextEditingController();
  final regPhoneController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regCompanyController = TextEditingController();
  final regLicenseController = TextEditingController();
  final selectedRole = AppConstants.roleBuyer.obs;
  final agreeToTerms = true.obs;

  // Forgot Password Controller
  final forgotEmailController = TextEditingController();

  UserModel? get currentUser => _authRepo.currentUser.value;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleAdminPasswordVisibility() {
    isAdminPasswordHidden.value = !isAdminPasswordHidden.value;
  }

  /// Quick Demo fill for regular roles ONLY (Customer, Buyer, Seller, Agent).
  void fillDemoAccount(String role) {
    switch (role.toLowerCase()) {
      case 'customer':
        emailController.text = 'customer@pms.com';
        passwordController.text = 'password123';
        break;
      case 'seller':
        emailController.text = 'seller@pms.com';
        passwordController.text = 'password123';
        break;
      case 'agent':
        emailController.text = 'agent@pms.com';
        passwordController.text = 'password123';
        break;
      case 'buyer':
      default:
        emailController.text = 'buyer@pms.com';
        passwordController.text = 'password123';
        break;
    }
  }

  void fillDemoAdmin() {
    adminEmailController.text = 'admin@pms.com';
    adminPasswordController.text = 'Admin@1234';
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      final user = await _authRepo.login(
        emailController.text,
        passwordController.text,
      );

      Get.snackbar(
        'Welcome Back!',
        'Signed in as ${user.name} (${user.role})',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );

      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      Get.snackbar(
        'Sign-In Notice',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> adminLogin() async {
    if (!adminLoginFormKey.currentState!.validate()) return;

    isAdminLoading.value = true;
    try {
      final admin = await _authRepo.adminLogin(
        adminEmailController.text,
        adminPasswordController.text,
      );

      Get.snackbar(
        'Administrator Verified',
        'Signed in to Admin Portal as ${admin.name}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );

      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      Get.snackbar(
        'Admin Authentication Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isAdminLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    if (!agreeToTerms.value) {
      Get.snackbar(
        'Terms & Privacy Required',
        'Please accept the Terms of Service & Privacy Policy to create an account.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final user = await _authRepo.register(
        name: regNameController.text,
        username: regUsernameController.text.trim().isNotEmpty
            ? regUsernameController.text.trim()
            : null,
        email: regEmailController.text,
        phone: regPhoneController.text,
        password: regPasswordController.text,
        role: selectedRole.value,
        companyName: selectedRole.value == AppConstants.roleAgent
            ? regCompanyController.text
            : null,
        licenseNumber: selectedRole.value == AppConstants.roleAgent
            ? regLicenseController.text
            : null,
      );

      Get.snackbar(
        'Registration Successful',
        'Account created for ${user.name} as ${user.role}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );

      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      Get.snackbar(
        'Registration Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword() async {
    if (!forgotFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      await _authRepo.sendPasswordResetEmail(forgotEmailController.text);
      Get.back();
      Get.snackbar(
        'Reset Link Sent',
        'A secure password reset link was sent to ${forgotEmailController.text}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        'Reset Failed',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    Get.offAllNamed(Routes.login);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    adminEmailController.dispose();
    adminPasswordController.dispose();
    regNameController.dispose();
    regUsernameController.dispose();
    regEmailController.dispose();
    regPhoneController.dispose();
    regPasswordController.dispose();
    regCompanyController.dispose();
    regLicenseController.dispose();
    forgotEmailController.dispose();
    super.onClose();
  }
}
