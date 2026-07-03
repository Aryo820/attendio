/// Daftar path endpoint API (relatif terhadap [AppConstants.baseUrl]).
///
/// Dipetakan dari koleksi Postman "ABSENSI PPKD B6".
class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/api/register';
  static const String login = '/api/login';
  static const String forgotPassword = '/api/forgot-password';
  static const String resetPassword = '/api/reset-password';

  // Absensi
  static const String checkIn = '/api/absen/check-in';
  static const String checkOut = '/api/absen/check-out';
  static const String izin = '/api/izin';
  static const String absenToday = '/api/absen/today';
  static const String absenStats = '/api/absen/stats';
  static const String absenHistory = '/api/absen/history';
  static String deleteAbsen(int id) => '/api/absen/$id';

  // Profil & user
  static const String profile = '/api/profile';
  static const String profilePhoto = '/api/profile/photo';
  static const String users = '/api/users';
  static const String deviceToken = '/api/device-token';

  // Data master
  static const String trainings = '/api/trainings';
  static String trainingDetail(int id) => '/api/trainings/$id';
  static const String batches = '/api/batches';
}
