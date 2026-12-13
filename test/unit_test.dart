import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:properties_management_system/core/constants/app_constants.dart';
import 'package:properties_management_system/core/services/storage_service.dart';
import 'package:properties_management_system/core/utils/currency_formatter.dart';
import 'package:properties_management_system/data/models/complaint_model.dart';
import 'package:properties_management_system/data/models/requirement_model.dart';
import 'package:properties_management_system/data/repositories/admin_repository.dart';
import 'package:properties_management_system/data/repositories/auth_repository.dart';
import 'package:properties_management_system/data/repositories/document_repository.dart';
import 'package:properties_management_system/data/repositories/inspection_repository.dart';
import 'package:properties_management_system/data/repositories/property_repository.dart';
import 'package:properties_management_system/data/repositories/verification_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storageService;
  late AuthRepository authRepo;
  late PropertyRepository propertyRepo;
  late InspectionRepository inspectionRepo;
  late DocumentRepository documentRepo;
  late AdminRepository adminRepo;
  late VerificationRepository verificationRepo;

  Future<void> initRepos() async {
    Get.reset();
    storageService = await StorageService.init();
    authRepo = Get.put(AuthRepository(storageService));
    propertyRepo = Get.put(PropertyRepository(storageService));
    inspectionRepo = Get.put(InspectionRepository());
    documentRepo = Get.put(DocumentRepository());
    adminRepo = Get.put(AdminRepository(storageService));
    verificationRepo = Get.put(VerificationRepository(storageService));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initRepos();
  });

  tearDown(() {
    Get.reset();
  });

  group('Separate Admin Auth & Role-Based Access Control', () {
    test('Regular login blocks Admin accounts and Admin login rejects non-admins', () async {
      // Admin cannot log in through regular login
      await expectLater(
        () => authRepo.login('admin@pms.com', 'password123'),
        throwsException,
      );

      // Non-admin cannot log in through Admin portal
      await expectLater(
        () => authRepo.adminLogin('buyer@pms.com', 'Admin@1234'),
        throwsException,
      );

      // Admin login succeeds only with authorized Admin credentials
      final admin = await authRepo.adminLogin('admin@pms.com', 'Admin@1234');
      expect(admin.isAdmin, isTrue);
    });

    test('Regular users cannot register as Admin or switch role to Admin', () async {
      await expectLater(
        () => authRepo.register(
          name: 'Hacker',
          email: 'hacker@pms.com',
          phone: '+8801700000000',
          password: 'password123',
          role: 'Admin',
        ),
        throwsException,
      );

      await authRepo.login('buyer@pms.com', 'password123');
      await expectLater(() => authRepo.switchRole('Admin'), throwsException);
      expect(authRepo.currentUser.value!.isAdmin, isFalse);

      // Regular switching between Customer, Buyer, Seller, Agent is allowed
      await authRepo.switchRole('Customer');
      expect(authRepo.currentUser.value!.role, 'Customer');
      await authRepo.switchRole('Agent');
      expect(authRepo.currentUser.value!.role, 'Agent');
    });
  });

  group('User Verification Appeal & Admin Verification System', () {
    test('Regular user submits verification appeal and Admin approves/rejects it', () async {
      final agent = await authRepo.login('agent@pms.com', 'password123');
      expect(agent.verificationStatus, AppConstants.verificationNotVerified);

      final req = await verificationRepo.submitVerificationRequest(
        documentType: 'National ID Card (NID)',
        documentNumber: 'NID-99887766',
        documentFileName: 'agent_nid.pdf',
        notes: 'Valid NID attached',
      );
      expect(req.status, AppConstants.verificationPending);
      expect(authRepo.currentUser.value!.verificationStatus, AppConstants.verificationPending);

      // Non-admin cannot approve verification requests
      await expectLater(
        () => verificationRepo.approveRequest(req.id),
        throwsException,
      );

      // Admin logs in and approves verification
      await authRepo.adminLogin('admin@pms.com', 'Admin@1234');
      await verificationRepo.approveRequest(req.id, feedback: 'NID verified');

      final updatedAgent = authRepo.allUsers.firstWhere((u) => u.id == agent.id);
      expect(updatedAgent.verificationStatus, AppConstants.verificationVerified);
      expect(updatedAgent.isVerified, isTrue);

      // Simulate app restart and confirm verification badge persists
      await initRepos();
      final persistedAgent = authRepo.allUsers.firstWhere((u) => u.id == agent.id);
      expect(persistedAgent.isVerified, isTrue);
    });
  });

  group('Admin Product Removal & Persistence', () {
    test('Non-admin cannot remove listings via adminRemoveProperty', () async {
      await authRepo.login('buyer@pms.com', 'password123');
      final propId = propertyRepo.properties.first.id;
      await expectLater(() => propertyRepo.adminRemoveProperty(propId), throwsException);
    });

    test('Admin removes Flat/Land listing and cleans up search & wishlists across restart', () async {
      final flatId = propertyRepo.flats.first.id;
      propertyRepo.toggleFavorite(flatId);
      expect(propertyRepo.isFavorite(flatId), isTrue);

      await authRepo.adminLogin('admin@pms.com', 'Admin@1234');
      await propertyRepo.adminRemoveProperty(flatId);

      expect(propertyRepo.getPropertyById(flatId), isNull);
      expect(propertyRepo.isFavorite(flatId), isFalse);
      expect(propertyRepo.searchProperties().any((p) => p.id == flatId), isFalse);

      // Verify removal persists after restart
      await initRepos();
      expect(propertyRepo.getPropertyById(flatId), isNull);
      expect(propertyRepo.isFavorite(flatId), isFalse);
    });
  });

  group('Property Reporting & Admin Complaint Management', () {
    test('User reports property and Admin updates report status with feedback', () async {
      final buyer = await authRepo.login('buyer@pms.com', 'password123');
      final targetProp = propertyRepo.properties.first;

      final report = ComplaintModel(
        id: 'RPT-TEST-1',
        propertyId: targetProp.id,
        propertyTitle: targetProp.title,
        submittedByUserId: buyer.id,
        submittedByUserName: buyer.name,
        submittedByRole: buyer.role,
        reason: 'Incorrect Price or Property Size',
        subject: 'Incorrect Price',
        description: 'Listed price differs from verified brochure.',
        status: AppConstants.reportPending,
        createdAt: DateTime.now(),
      );

      await adminRepo.submitComplaint(report);
      expect(adminRepo.complaints.any((c) => c.id == 'RPT-TEST-1'), isTrue);

      // Non-admin cannot change report status
      await expectLater(
        () => adminRepo.updateComplaintStatus('RPT-TEST-1', AppConstants.reportFixed),
        throwsException,
      );

      // Admin updates status and provides feedback
      await authRepo.adminLogin('admin@pms.com', 'Admin@1234');
      await adminRepo.updateComplaintStatus(
        'RPT-TEST-1',
        AppConstants.reportFixed,
        resolution: 'Seller updated the asking price.',
      );

      final updated = adminRepo.complaints.firstWhere((c) => c.id == 'RPT-TEST-1');
      expect(updated.status, AppConstants.reportFixed);
      expect(updated.resolutionNotes, 'Seller updated the asking price.');
    });
  });

  group('Property Search, Wishlist, Requirement Matching & Formatters', () {
    test('Search filters by keyword, location and property type', () {
      final gulshanResults = propertyRepo.searchProperties(query: 'Gulshan');
      expect(gulshanResults.isNotEmpty, isTrue);
      expect(gulshanResults.first.area.contains('Gulshan'), isTrue);

      final flatsOnly = propertyRepo.searchProperties(propertyType: 'Flat');
      expect(flatsOnly.every((p) => p.isFlat), isTrue);

      final landOnly = propertyRepo.searchProperties(propertyType: 'Land');
      expect(landOnly.every((p) => p.isLand), isTrue);
    });

    test('Comparison list enforces 4 properties limit', () {
      propertyRepo.clearCompare();
      for (int i = 0; i < 4; i++) {
        expect(propertyRepo.toggleCompare(propertyRepo.properties[i].id), isTrue);
      }
      expect(propertyRepo.compareIds.length, 4);
      expect(propertyRepo.toggleCompare('PROP-EXTRA'), isFalse);
    });

    test('Buyer requirement matching returns scored matches', () {
      final req = RequirementModel(
        id: 'REQ-TEST',
        buyerId: 'USR-BUYER-01',
        buyerName: 'Rahim Chowdhury',
        buyerPhone: '+880 1711 000111',
        buyerEmail: 'buyer@pms.com',
        propertyType: 'Flat',
        preferredDivision: 'Dhaka',
        preferredDistrict: 'Dhaka',
        preferredAreas: ['Gulshan 2'],
        minBudget: 20000000,
        maxBudget: 35000000,
        minSize: 2000,
        maxSize: 3000,
        minBedrooms: 3,
        createdAt: DateTime.now(),
      );

      final matches = propertyRepo.matchPropertiesForRequirement(req);
      expect(matches.isNotEmpty, isTrue);
      expect(matches.first['score'], greaterThanOrEqualTo(50));
    });

    test('Inspections, Documents, and CurrencyFormatter work properly', () {
      expect(inspectionRepo.getInspectionsForProperty('PROP-101').isNotEmpty, isTrue);
      expect(documentRepo.getDocumentsForProperty('PROP-101').isNotEmpty, isTrue);
      expect(CurrencyFormatter.format(32500000), '৳ 3.25 Crore');
      expect(CurrencyFormatter.format(500000), '৳ 5 Lakh');
    });
  });
}
