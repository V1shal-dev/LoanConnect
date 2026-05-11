import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';

// Core
import 'core/theme/app_theme.dart';
import 'core/constants/app_routes.dart';

// Business Logic
import 'business_logic/cubits/theme_cubit.dart';
import 'business_logic/blocs/auth_bloc.dart';
import 'business_logic/blocs/contact_bloc.dart';

// Repositories
import 'data/repositories/auth_repository.dart';
import 'data/repositories/contact_repository.dart';

// Presentation - Auth
import 'presentation/auth/splash_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/auth/forgot_password_screen.dart';

// Presentation - Admin
import 'presentation/admin/dashboard/admin_dashboard_screen.dart';
import 'presentation/admin/employees/employee_management_screen.dart';
import 'presentation/admin/contacts/contact_upload_screen.dart';
import 'presentation/admin/contacts/all_contacts_screen.dart';
import 'presentation/admin/tracking/live_tracking_screen.dart';
import 'presentation/admin/analytics/analytics_screen.dart';

// Presentation - Employee
import 'presentation/employee/dashboard/employee_dashboard_screen.dart';
import 'presentation/employee/contacts/my_contacts_screen.dart';

// Presentation - Common
import 'presentation/common/profile_screen.dart';
import 'presentation/common/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const LoanConnectApp());
}

class LoanConnectApp extends StatelessWidget {
  const LoanConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => ContactRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => ThemeCubit()),
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ContactBloc(
              contactRepository: context.read<ContactRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'LoanConnect',
              debugShowCheckedModeBanner: false,

              // Theme Configuration
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,

              // Initial Route
              initialRoute: AppRoutes.splash,

              // Routes
              routes: {
                // Auth Routes
                AppRoutes.splash: (context) => const SplashScreen(),
                AppRoutes.login: (context) => const LoginScreen(),
                AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),

                // Admin Routes
                AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
                AppRoutes.employeeManagement: (context) => const EmployeeManagementScreen(),
                AppRoutes.allContacts: (context) => const AllContactsScreen(),
                AppRoutes.liveTracking: (context) => const LiveTrackingScreen(),
                AppRoutes.analytics: (context) => const AnalyticsScreen(),

                // Employee Routes
                AppRoutes.employeeDashboard: (context) => const EmployeeDashboardScreen(),
                AppRoutes.myContacts: (context) => const MyContactsScreen(),

                // Common Routes
                AppRoutes.profile: (context) => const ProfileScreen(),
                AppRoutes.settings: (context) => const SettingsScreen(),
              },

              // Route Generator for dynamic routes
              onGenerateRoute: (settings) {
                // Handle routes with parameters here
                if (settings.name == AppRoutes.contactUpload) {
                  final args = settings.arguments as Map<String, dynamic>?;
                  if (args != null && args.containsKey('adminId')) {
                    return MaterialPageRoute(
                      builder: (context) => ContactUploadScreen(
                        adminId: args['adminId'] as String,
                      ),
                    );
                  }
                }
                return null;
              },

              // Unknown Route
              onUnknownRoute: (settings) {
                return MaterialPageRoute(
                  builder: (context) => const SplashScreen(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}