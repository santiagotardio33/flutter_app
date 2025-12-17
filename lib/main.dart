import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/session_provider.dart';
import 'providers/speaker_provider.dart';
import 'providers/participant_provider.dart';
import 'providers/registration_provider.dart';
import 'providers/attendance_provider.dart';
import 'services/api_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'core/theme/app_theme.dart';
import 'features/events/mvi/event_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService: ApiService(), prefs: prefs),
        ),
        ChangeNotifierProxyProvider<AuthProvider, EventProvider>(
          create: (_) => EventProvider(apiService: ApiService()),
          update: (_, auth, __) => EventProvider(apiService: ApiService()),
        ),
        ChangeNotifierProvider(
          create: (_) => EventViewModel(apiService: ApiService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SessionProvider>(
          create: (_) => SessionProvider(apiService: ApiService()),
          update: (_, auth, __) => SessionProvider(apiService: ApiService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SpeakerProvider>(
          create: (_) => SpeakerProvider(apiService: ApiService()),
          update: (_, auth, __) => SpeakerProvider(apiService: ApiService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ParticipantProvider>(
          create: (_) => ParticipantProvider(apiService: ApiService()),
          update: (_, auth, __) => ParticipantProvider(apiService: ApiService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RegistrationProvider>(
          create: (_) => RegistrationProvider(apiService: ApiService()),
          update: (_, auth, __) => RegistrationProvider(apiService: ApiService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AttendanceProvider>(
          create: (_) => AttendanceProvider(apiService: ApiService()),
          update: (_, auth, __) => AttendanceProvider(apiService: ApiService()),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp(
            title: 'EMSX - Event Management',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: authProvider.isAuthenticated
                ? const DashboardScreen()
                : const LoginScreen(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => const DashboardScreen(),
            },
          );
        },
      ),
    );
  }
}

