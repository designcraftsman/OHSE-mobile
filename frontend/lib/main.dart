import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/features/auth/auth_wrapper.dart';
import 'package:oshapp/features/auth/login_screen.dart';
import 'package:oshapp/features/auth/activation_screen.dart';
import 'package:oshapp/features/employee/profile_completion_screen.dart';
import 'package:oshapp/features/dashboards/admin_dashboard_screen.dart';
import 'package:oshapp/features/dashboards/doctor_dashboard_screen.dart';
import 'package:oshapp/features/dashboards/employee_dashboard_screen.dart';
import 'package:oshapp/features/dashboards/hse_dashboard_screen.dart';
import 'package:oshapp/features/dashboards/nurse_dashboard_screen.dart';
import 'package:oshapp/features/dashboards/rh_dashboard_screen.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'package:oshapp/shared/services/navigation_service.dart';
import 'package:oshapp/shared/config/app_theme.dart';
import 'package:oshapp/generated/l10n/app_localizations.dart';
import 'package:oshapp/features/medical_documents/medical_documents_list_screen.dart';
import 'package:oshapp/features/medical_documents/medical_documents_demo_screen.dart';
import 'package:oshapp/features/medical_documents/medical_documents_debug_screen.dart';
import 'package:oshapp/features/medical_documents/create_medical_document_screen.dart';
import 'package:oshapp/features/medical_documents/view_medical_document_screen.dart';
import 'package:oshapp/features/medical_documents/edit_medical_document_screen.dart';
import 'package:oshapp/shared/models/medical_document.dart';
import 'package:oshapp/features/appointments/appointment_action_handler_screen.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerSingleton<NavigationService>(NavigationService());
  getIt.registerSingleton<ApiService>(ApiService());
  getIt.registerLazySingleton<AuthService>(
      () => AuthService(getIt<ApiService>()));
}

void main() {
  setupLocator();
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize AuthService right after setting up the locator
  getIt<AuthService>().init();
  runApp(const OSHApp());
}

class OSHApp extends StatelessWidget {
  const OSHApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: getIt<ApiService>()),
        ChangeNotifierProvider<AuthService>.value(value: getIt<AuthService>()),
      ],
      child: MaterialApp(
        navigatorKey: getIt<NavigationService>().navigatorKey,
        title: 'OSHApp',
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AuthWrapper(),
        // The onGenerateRoute logic is removed. AuthWrapper handles the initial screen.
        // Subsequent navigation should be handled via Navigator.pushNamed or similar
        // within the app's feature widgets, using the routes defined below.
        routes: {
          '/login': (context) => const LoginScreen(),
          '/activation': (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            String email = '';
            String? password;
            if (args is Map) {
              email = (args['email'] as String?) ?? '';
              password = args['password'] as String?;
            } else if (args is String) {
              email = args;
            }
            return ActivationScreen(email: email, password: password);
          },
          '/profile_completion': (context) {
            final employeeId =
                ModalRoute.of(context)?.settings.arguments as int?;
            return ProfileCompletionScreen(employeeId: employeeId ?? 0);
          },
          // Dashboard routes can be used for in-app navigation after login.
          '/admin_home': (context) =>
              AdminDashboardScreen(user: getIt<AuthService>().user!),
          '/rh_home': (context) =>
              RHDashboardScreen(user: getIt<AuthService>().user!),
          '/doctor_home': (context) =>
              DoctorDashboardScreen(user: getIt<AuthService>().user!),
          '/nurse_home': (context) =>
              NurseDashboardScreen(user: getIt<AuthService>().user!),
          '/hse_home': (context) =>
              HseDashboardScreen(user: getIt<AuthService>().user!),
          '/employee_home': (context) =>
              EmployeeDashboardScreen(user: getIt<AuthService>().user!),
          '/medical_documents': (context) => const MedicalDocumentsListScreen(),
          '/medical_documents_demo': (context) =>
              const MedicalDocumentsDemoScreen(),
          '/medical_documents_debug': (context) =>
              const MedicalDocumentsDebugScreen(),
          '/create_medical_document': (context) =>
              const CreateMedicalDocumentScreen(),
          '/view_medical_document': (context) {
            final args = ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>?;
            final documentId = args?['documentId'] as int? ?? 0;
            return ViewMedicalDocumentScreen(documentId: documentId);
          },
          '/edit_medical_document': (context) {
            final args = ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>?;
            final document = args?['document'] as MedicalDocument?;
            if (document == null) {
              return const Scaffold(
                body: Center(child: Text('Document non trouvé')),
              );
            }
            return EditMedicalDocumentScreen(document: document);
          },
        },
        onGenerateRoute: (settings) {
          final name = settings.name ?? '';
          // Support deep links like:
          //   /appointment_action?id=123&action=confirm
          //   /open/appointment?id=123&action=propose
          if (name.startsWith('/appointment_action') ||
              name.startsWith('/open/appointment')) {
            final uri = Uri.parse(name);
            final idStr = uri.queryParameters['id'];
            final action = uri.queryParameters['action'];
            final id = int.tryParse(idStr ?? '');
            if (id == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(
                      child: Text('Lien invalide: identifiant manquant.')),
                ),
              );
            }

            final auth = getIt<AuthService>();
            if (!auth.isAuthenticated) {
              // Defer this route until after login
              auth.setPendingRoute(name, settings.arguments);
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            }

            return MaterialPageRoute(
              builder: (_) => AppointmentActionHandlerScreen(
                appointmentId: id,
                action: action,
              ),
              settings: settings,
            );
          }
          return null;
        },
      ),
    );
  }
}
