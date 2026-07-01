import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'absensi/api/api_service.dart';
import 'absensi/pages/dashboard_page.dart';
import 'absensi/pages/edit_profile_page.dart';
import 'absensi/pages/history_page.dart';
import 'absensi/pages/login_page.dart';
import 'absensi/pages/profile_page.dart';
import 'absensi/pages/register_page.dart';
import 'absensi/providers/absen_provider.dart';
import 'absensi/providers/auth_provider.dart';
import 'absensi/providers/theme_provider.dart';
import 'absensi/services/location_service.dart';
import 'absensi/utils/constants.dart';
import 'absensi/utils/theme.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const AttendioApp());
}

class AttendioApp extends StatelessWidget {
  const AttendioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final locationService = LocationService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (_) => AuthProvider(apiService)),
        ChangeNotifierProvider(
          create: (_) => AbsenProvider(apiService, locationService),
        ),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, themeProvider, authProvider, _) {
          ApiService.setUnauthorizedCallback(() async {
            await authProvider.logout();
            appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
              '/login',
              (_) => false,
            );
          });

          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.themeMode,
            routes: {
              '/login': (_) => const LoginPage(),
              '/register': (_) => const RegisterPage(),
              '/dashboard': (_) => const DashboardPage(),
              '/history': (_) => const HistoryPage(),
              '/profile': (_) => const ProfilePage(),
              '/edit-profile': (_) => const EditProfilePage(),
            },
            home: const SplashPage(),
          );
        },
      ),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthProvider>();
    final restored = await auth.restoreSession();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(restored ? '/dashboard' : '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
