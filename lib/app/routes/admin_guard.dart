import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import 'app_routes.dart';

/// Route-level Access Control Middleware preventing unauthorized users
/// from opening the Admin Dashboard or administrative interfaces.
class AdminGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authRepo = Get.find<AuthRepository>();
    final user = authRepo.currentUser.value;
    if (user == null) {
      return const RouteSettings(name: Routes.adminLogin);
    }
    if (!user.isAdmin) {
      Future.microtask(() {
        Get.snackbar(
          'Access Denied',
          'Administrator privileges are required to access this area.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      });
      return const RouteSettings(name: Routes.dashboard);
    }
    return null;
  }
}
