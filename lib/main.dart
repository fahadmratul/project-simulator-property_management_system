import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/services/storage_service.dart';
import 'core/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storage Service
  final storageService = await StorageService.init();

  // Initialize Supabase if configured in settings
  final supabaseUrl = storageService.getSupabaseUrl();
  final supabaseAnonKey = storageService.getSupabaseAnonKey();
  if (supabaseUrl != null && supabaseAnonKey != null) {
    await SupabaseService.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  // Load saved theme preference
  final savedTheme = storageService.getThemeMode();
  ThemeMode initialThemeMode = ThemeMode.light;
  if (savedTheme == 'dark') {
    initialThemeMode = ThemeMode.dark;
  } else if (savedTheme == 'system') {
    initialThemeMode = ThemeMode.system;
  }

  runApp(PropertyManagementApp(
    storageService: storageService,
    initialThemeMode: initialThemeMode,
  ));
}

class PropertyManagementApp extends StatelessWidget {
  final StorageService storageService;
  final ThemeMode initialThemeMode;

  const PropertyManagementApp({
    super.key,
    required this.storageService,
    required this.initialThemeMode,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: initialThemeMode,
      initialBinding: InitialBinding(storageService),
      initialRoute: Routes.login, // Login page is first route
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
    );
  }
}
