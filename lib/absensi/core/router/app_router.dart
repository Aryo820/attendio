import 'package:flutter/material.dart';

import '../../features/absen/screens/history_screen.dart';
import '../../features/absen/screens/izin_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/home/screens/main_nav_screen.dart';
import '../../features/master/screens/training_detail_screen.dart';
import '../../features/master/screens/training_list_screen.dart';
import '../../features/master/screens/users_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';

/// Nama route terpusat.
class Routes {
  Routes._();
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const home = '/home';
  static const izin = '/izin';
  static const history = '/history';
  static const editProfile = '/edit-profile';
  static const trainingList = '/trainings';
  static const trainingDetail = '/training-detail';
  static const users = '/users';
}

/// Generator route aplikasi.
class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return _page(const SplashScreen());
      case Routes.login:
        return _page(const LoginScreen());
      case Routes.register:
        return _page(const RegisterScreen());
      case Routes.forgotPassword:
        return _page(const ForgotPasswordScreen());
      case Routes.resetPassword:
        return _page(ResetPasswordScreen(email: settings.arguments as String?));
      case Routes.home:
        return _page(const MainNavScreen());
      case Routes.izin:
        return _page(const IzinScreen());
      case Routes.history:
        return _page(const HistoryScreen());
      case Routes.editProfile:
        return _page(const EditProfileScreen());
      case Routes.trainingList:
        return _page(const TrainingListScreen());
      case Routes.trainingDetail:
        return _page(TrainingDetailScreen(id: settings.arguments as int));
      case Routes.users:
        return _page(const UsersScreen());
      default:
        return _page(
          Scaffold(
            body: Center(child: Text('Route tidak ditemukan: ${settings.name}')),
          ),
        );
    }
  }

  static MaterialPageRoute _page(Widget child) =>
      MaterialPageRoute(builder: (_) => child);
}
