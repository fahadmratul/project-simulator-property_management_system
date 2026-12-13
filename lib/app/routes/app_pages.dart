import 'package:get/get.dart';
import 'app_routes.dart';
import 'admin_guard.dart';

// Authentication
import '../../modules/authentication/controllers/auth_controller.dart';
import '../../modules/authentication/views/login_view.dart';
import '../../modules/authentication/views/admin_login_view.dart';
import '../../modules/authentication/views/register_view.dart';
import '../../modules/authentication/views/forgot_password_view.dart';

// Dashboard
import '../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../modules/dashboard/views/dashboard_view.dart';

// Listings & Search
import '../../modules/property_listing/controllers/listing_controller.dart';
import '../../modules/property_listing/views/property_listing_view.dart';
import '../../modules/property_search/controllers/search_controller.dart';
import '../../modules/property_search/views/property_search_view.dart';
import '../../modules/property_details/controllers/property_details_controller.dart';
import '../../modules/property_details/views/property_details_view.dart';

// Add & Manage
import '../../modules/add_property/controllers/add_property_controller.dart';
import '../../modules/add_property/views/add_property_view.dart';
import '../../modules/manage_property/controllers/manage_property_controller.dart';
import '../../modules/manage_property/views/manage_property_view.dart';

// Comparison & Wishlist
import '../../modules/property_comparison/controllers/comparison_controller.dart';
import '../../modules/property_comparison/views/comparison_view.dart';
import '../../modules/wishlist/controllers/wishlist_controller.dart';
import '../../modules/wishlist/views/wishlist_view.dart';

// Matching & Inspection
import '../../modules/requirement_matching/controllers/requirement_controller.dart';
import '../../modules/requirement_matching/views/requirement_view.dart';
import '../../modules/inspection_report/controllers/inspection_controller.dart';
import '../../modules/inspection_report/views/inspection_report_view.dart';

// Document & Admin
import '../../modules/document_management/controllers/document_controller.dart';
import '../../modules/document_management/views/document_management_view.dart';
import '../../modules/admin/controllers/admin_controller.dart';
import '../../modules/admin/views/admin_view.dart';

// Profile & Settings
import '../../modules/profile/controllers/profile_controller.dart';
import '../../modules/profile/views/profile_view.dart';
import '../../modules/settings/controllers/settings_controller.dart';
import '../../modules/settings/views/settings_view.dart';
import '../../modules/settings/views/privacy_policy_view.dart';
import '../../modules/settings/views/request_verification_view.dart';

class AppPages {
  static const initial = Routes.login;

  static final routes = [
    // 1. Authentication Interfaces
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: Routes.adminLogin,
      page: () => const AdminLoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),

    // 2. Dashboard Interface
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DashboardController>(() => DashboardController());
      }),
    ),

    // 3. Property Listing Interface
    GetPage(
      name: Routes.propertyListing,
      page: () => const PropertyListingView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ListingController>(() => ListingController());
      }),
    ),

    // 4. Property Search & Filter Interface
    GetPage(
      name: Routes.propertySearch,
      page: () => const PropertySearchView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SearchControllerPMS>(() => SearchControllerPMS());
      }),
    ),

    // 5. Property Details Interface
    GetPage(
      name: Routes.propertyDetails,
      page: () => const PropertyDetailsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PropertyDetailsController>(() => PropertyDetailsController());
      }),
    ),

    // 6. Add Property Interface
    GetPage(
      name: Routes.addProperty,
      page: () => const AddPropertyView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AddPropertyController>(() => AddPropertyController());
      }),
    ),

    // 7. Manage Property Interface
    GetPage(
      name: Routes.manageProperty,
      page: () => const ManagePropertyView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ManagePropertyController>(() => ManagePropertyController());
      }),
    ),

    // 8. Property Comparison Interface
    GetPage(
      name: Routes.propertyComparison,
      page: () => const ComparisonView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ComparisonController>(() => ComparisonController());
      }),
    ),

    // 9. Wishlist & Favorite Interface
    GetPage(
      name: Routes.wishlist,
      page: () => const WishlistView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<WishlistController>(() => WishlistController());
      }),
    ),

    // 10. Requirement Matching Interface
    GetPage(
      name: Routes.requirementMatching,
      page: () => const RequirementMatchingView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<RequirementController>(() => RequirementController());
      }),
    ),

    // 11. Property Inspection Report Interface
    GetPage(
      name: Routes.inspectionReport,
      page: () => const InspectionReportView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<InspectionController>(() => InspectionController());
      }),
    ),

    // 12. Property Document Management Interface
    GetPage(
      name: Routes.documentManagement,
      page: () => const DocumentManagementView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DocumentController>(() => DocumentController());
      }),
    ),

    // 13. Admin Management Interface (Protected by AdminGuard)
    GetPage(
      name: Routes.adminManagement,
      page: () => const AdminView(),
      middlewares: [AdminGuard()],
      binding: BindingsBuilder(() {
        Get.lazyPut<AdminController>(() => AdminController());
      }),
    ),

    // 14. Profile Interface
    GetPage(
      name: Routes.profile,
      page: () => const ProfileView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProfileController>(() => ProfileController());
      }),
    ),

    // 15. Settings, Privacy Policy & Verification Appeal Interfaces
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SettingsController>(() => SettingsController());
      }),
    ),
    GetPage(
      name: Routes.privacyPolicy,
      page: () => const PrivacyPolicyView(),
    ),
    GetPage(
      name: Routes.requestVerification,
      page: () => const RequestVerificationView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SettingsController>(() => SettingsController());
      }),
    ),
  ];
}
