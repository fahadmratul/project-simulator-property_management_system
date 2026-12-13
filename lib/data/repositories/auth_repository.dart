import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/mock_data.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/supabase_service.dart';

class AuthRepository extends GetxService {
  final StorageService storageService;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxList<UserModel> allUsers = <UserModel>[].obs;

  AuthRepository(this.storageService);

  @override
  void onInit() {
    super.onInit();
    final cachedUsers = storageService.getAllUsers();
    if (cachedUsers != null && cachedUsers.isNotEmpty) {
      allUsers.assignAll(cachedUsers);
    } else {
      allUsers.assignAll(MockData.sampleUsers);
      storageService.saveAllUsers(allUsers);
    }

    // Load saved session if any; never silently grant Admin without session
    final savedUser = storageService.getUser();
    if (savedUser != null) {
      final latest = allUsers.firstWhereOrNull((u) => u.id == savedUser.id);
      currentUser.value = latest ?? savedUser;
    }
  }

  bool get isAuthenticated => currentUser.value != null;
  bool get isAdmin => currentUser.value?.isAdmin ?? false;

  /// Enforces backend/repository-level Admin authorization check.
  void requireAdmin() {
    final user = currentUser.value;
    if (user == null || !user.isAdmin) {
      throw Exception('Access Denied: Administrator authorization is required.');
    }
  }

  Future<void> _persistUsers() async {
    await storageService.saveAllUsers(allUsers.toList());
  }

  /// Standard login for Customer, Buyer, Seller, and Agent accounts.
  /// Admin accounts are blocked here and must use [adminLogin].
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final cleanEmail = email.trim().toLowerCase();

    // If Supabase is configured, authenticate against Supabase Auth + profiles
    final sb = SupabaseService.client;
    if (sb != null) {
      final res = await sb.auth.signInWithPassword(email: cleanEmail, password: password);
      final uid = res.user?.id;
      if (uid == null) throw Exception('Authentication failed.');
      final profileData = await sb.from('profiles').select().eq('id', uid).maybeSingle();
      if (profileData == null) throw Exception('User profile not found in database.');
      final user = UserModel.fromJson(Map<String, dynamic>.from(profileData));
      if (user.isAdmin) {
        await sb.auth.signOut();
        throw Exception('Administrator accounts must sign in via the dedicated Admin Login portal.');
      }
      currentUser.value = user;
      await storageService.saveUser(user);
      return user;
    }

    final existing = allUsers.firstWhereOrNull(
      (u) => u.email.toLowerCase() == cleanEmail,
    );

    if (existing != null) {
      if (existing.isAdmin) {
        throw Exception('Administrator accounts must sign in via the dedicated Admin Login portal.');
      }
      currentUser.value = existing;
      await storageService.saveUser(existing);
      return existing;
    }

    // Create a standard Buyer account if not in mock list (never Admin)
    final baseUsername = cleanEmail.split('@').first.replaceAll(RegExp(r'[^a-z0-9_]'), '_');
    final newUser = UserModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      username: baseUsername,
      name: cleanEmail.split('@').first.capitalizeFirst ?? 'User',
      email: cleanEmail,
      phone: '+880 1700 000000',
      role: AppConstants.roleBuyer,
      verificationStatus: AppConstants.verificationNotVerified,
      isVerified: false,
      createdAt: DateTime.now(),
    );
    allUsers.add(newUser);
    await _persistUsers();
    currentUser.value = newUser;
    await storageService.saveUser(newUser);
    return newUser;
  }

  /// Dedicated Admin login flow. Rejects non-admin accounts and checks credentials.
  Future<UserModel> adminLogin(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final cleanEmail = email.trim().toLowerCase();

    final sb = SupabaseService.client;
    if (sb != null) {
      final res = await sb.auth.signInWithPassword(email: cleanEmail, password: password);
      final uid = res.user?.id;
      if (uid == null) throw Exception('Admin authentication failed.');
      final profileData = await sb.from('profiles').select().eq('id', uid).maybeSingle();
      if (profileData == null) {
        await sb.auth.signOut();
        throw Exception('Unauthorized: Admin profile not found.');
      }
      final user = UserModel.fromJson(Map<String, dynamic>.from(profileData));
      if (!user.isAdmin) {
        await sb.auth.signOut();
        throw Exception('Access Denied: This account does not have Administrator privileges.');
      }
      currentUser.value = user;
      await storageService.saveUser(user);
      return user;
    }

    final adminUser = allUsers.firstWhereOrNull(
      (u) => u.email.toLowerCase() == cleanEmail || u.username.toLowerCase() == cleanEmail,
    );

    if (adminUser == null || !adminUser.isAdmin) {
      throw Exception('Access Denied: Only explicitly authorized Administrator accounts can sign in here.');
    }

    if (password != 'Admin@1234' && password != 'admin1234') {
      throw Exception('Invalid administrator passcode.');
    }

    currentUser.value = adminUser;
    await storageService.saveUser(adminUser);
    return adminUser;
  }

  /// Register a new regular user. Admin registration is strictly forbidden.
  Future<UserModel> register({
    required String name,
    String? username,
    required String email,
    required String phone,
    required String password,
    required String role,
    String? companyName,
    String? licenseNumber,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (role.toLowerCase() == AppConstants.roleAdmin.toLowerCase()) {
      throw Exception('Unauthorized: Cannot self-register as an Administrator.');
    }
    if (!AppConstants.regularRoles.any((r) => r.toLowerCase() == role.toLowerCase())) {
      throw Exception('Invalid account role selected.');
    }

    final cleanEmail = email.trim().toLowerCase();
    final existing = allUsers.firstWhereOrNull(
      (u) => u.email.toLowerCase() == cleanEmail,
    );
    if (existing != null) {
      throw Exception('An account with this email already exists.');
    }

    final sb = SupabaseService.client;
    if (sb != null) {
      final res = await sb.auth.signUp(email: cleanEmail, password: password);
      final uid = res.user?.id ?? 'USR-${DateTime.now().millisecondsSinceEpoch}';
      final newUser = UserModel(
        id: uid,
        username: username,
        name: name.trim(),
        email: cleanEmail,
        phone: phone.trim(),
        role: role,
        verificationStatus: AppConstants.verificationNotVerified,
        isVerified: false,
        createdAt: DateTime.now(),
        companyName: companyName,
        licenseNumber: licenseNumber,
      );
      await sb.from('profiles').insert(newUser.toJson());
      allUsers.add(newUser);
      await _persistUsers();
      currentUser.value = newUser;
      await storageService.saveUser(newUser);
      return newUser;
    }

    final newUser = UserModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      name: name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      role: role,
      verificationStatus: AppConstants.verificationNotVerified,
      isVerified: false,
      createdAt: DateTime.now(),
      companyName: companyName,
      licenseNumber: licenseNumber,
    );

    allUsers.add(newUser);
    await _persistUsers();
    currentUser.value = newUser;
    await storageService.saveUser(newUser);
    return newUser;
  }

  /// Regular users can switch only between non-Admin roles (Customer, Buyer, Seller, Agent).
  Future<void> switchRole(String role) async {
    if (role.toLowerCase() == AppConstants.roleAdmin.toLowerCase()) {
      throw Exception('Unauthorized: Regular users cannot switch to the Admin role.');
    }
    final cur = currentUser.value;
    if (cur == null) return;
    if (cur.isAdmin) {
      throw Exception('Admin accounts operate with fixed Administrator permissions.');
    }

    final updated = cur.copyWith(role: role);
    currentUser.value = updated;
    await storageService.saveUser(updated);

    final idx = allUsers.indexWhere((u) => u.id == cur.id);
    if (idx != -1) {
      allUsers[idx] = updated;
      await _persistUsers();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? companyName,
    String? licenseNumber,
  }) async {
    final cur = currentUser.value;
    if (cur == null) return;
    final updated = cur.copyWith(
      name: name,
      phone: phone,
      companyName: companyName,
      licenseNumber: licenseNumber,
    );
    currentUser.value = updated;
    await storageService.saveUser(updated);

    final idx = allUsers.indexWhere((u) => u.id == cur.id);
    if (idx != -1) {
      allUsers[idx] = updated;
      await _persistUsers();
    }
  }

  /// Admin-only: Update another user's verification status
  Future<void> setUserVerificationStatus(
    String userId,
    String status, {
    String? rejectionReason,
  }) async {
    requireAdmin();
    final idx = allUsers.indexWhere((u) => u.id == userId);
    if (idx == -1) return;

    final updated = allUsers[idx].copyWith(
      verificationStatus: status,
      isVerified: status == AppConstants.verificationVerified,
      verificationRejectionReason: rejectionReason,
    );
    allUsers[idx] = updated;
    await _persistUsers();

    if (currentUser.value?.id == userId) {
      currentUser.value = updated;
      await storageService.saveUser(updated);
    }
  }

  /// User self-action: Mark verification status as Pending upon appeal submission
  Future<void> markVerificationPending(String userId) async {
    final idx = allUsers.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final updated = allUsers[idx].copyWith(
      verificationStatus: AppConstants.verificationPending,
      isVerified: false,
      verificationSubmittedAt: DateTime.now(),
      verificationRejectionReason: '',
    );
    allUsers[idx] = updated;
    await _persistUsers();

    if (currentUser.value?.id == userId) {
      currentUser.value = updated;
      await storageService.saveUser(updated);
    }
  }

  /// Admin-only: Change user role (only authorized Admins)
  Future<void> adminUpdateUserRole(String userId, String newRole) async {
    requireAdmin();
    final idx = allUsers.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      allUsers[idx] = allUsers[idx].copyWith(role: newRole);
      await _persistUsers();
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword.trim().isEmpty) {
      throw Exception('Please enter your current password.');
    }
    if (newPassword.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }
    final sb = SupabaseService.client;
    if (sb != null) {
      await sb.auth.updateUser(UserAttributes(password: newPassword));
      return;
    }
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      throw Exception('Please enter a valid email address.');
    }
    final sb = SupabaseService.client;
    if (sb != null) {
      await sb.auth.resetPasswordForEmail(cleanEmail);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> logout() async {
    final sb = SupabaseService.client;
    if (sb != null) {
      try {
        await sb.auth.signOut();
      } catch (_) {}
    }
    currentUser.value = null;
    await storageService.clearUser();
  }
}
