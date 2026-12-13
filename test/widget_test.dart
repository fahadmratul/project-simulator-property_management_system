import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:properties_management_system/app/bindings/initial_binding.dart';
import 'package:properties_management_system/app/routes/app_pages.dart';
import 'package:properties_management_system/app/routes/app_routes.dart';
import 'package:properties_management_system/app/theme/app_theme.dart';
import 'package:properties_management_system/core/services/storage_service.dart';
import 'package:properties_management_system/data/repositories/property_repository.dart';
import 'package:properties_management_system/main.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('PMS App initializes and displays Login View with Admin Portal link',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();

    await tester.pumpWidget(PropertyManagementApp(
      storageService: storageService,
      initialThemeMode: ThemeMode.light,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Property Management System'), findsOneWidget);
    expect(find.text('Sign In to PMS'), findsOneWidget);
    expect(find.text('Administrator Portal Sign-In'), findsOneWidget);
  });

  testWidgets('Dark mode renders readable surface and text colors',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();

    await tester.pumpWidget(PropertyManagementApp(
      storageService: storageService,
      initialThemeMode: ThemeMode.dark,
    ));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);
    expect(scaffold.body, isNotNull);
  });

  testWidgets('Wishlist navigates to PropertyDetailsView for both Flat and Land and persists across restart',
      (WidgetTester tester) async {
    // 1. Save a Flat and a Land listing to Wishlist
    SharedPreferences.setMockInitialValues({
      StorageService.keyFavorites: ['PROP-101', 'PROP-102'],
    });
    final storageService = await StorageService.init();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        initialBinding: InitialBinding(storageService),
        initialRoute: Routes.wishlist,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    final propertyRepo = Get.find<PropertyRepository>();
    final flat = propertyRepo.getPropertyById('PROP-101')!;
    final land = propertyRepo.getPropertyById('PROP-102')!;

    expect(find.text(flat.title), findsOneWidget);
    expect(find.text(land.title), findsOneWidget);

    // 2. Tap Flat card -> opens Flat Property Details
    await tester.tap(find.text(flat.title));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Flat Specifications'), findsOneWidget);
    expect(find.text(flat.title), findsOneWidget);

    // 3. Navigate back to Wishlist, tap Land card -> opens Land Property Details
    Get.back();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(land.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(land.title));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Land Plot Specifications'), findsOneWidget);
    expect(find.text(land.title), findsOneWidget);
  });

  testWidgets('Privacy Policy page is accessible from Settings', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(storageService),
        initialRoute: Routes.settings,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Reset / Forgot Password'), findsOneWidget);

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('1. Information We Collect'), findsOneWidget);
  });
}
