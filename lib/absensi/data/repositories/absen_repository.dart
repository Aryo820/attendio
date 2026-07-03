import '../../core/config/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/date_formatter.dart';
import '../models/absen_model.dart';
import '../models/absen_stats_model.dart';

/// Repository absensi: check-in, check-out, izin, today, stats, history, delete.
class AbsenRepository {
  final DioClient _client;

  AbsenRepository(this._client);

  Future<AbsenModel> checkIn({
    required DateTime date,
    required DateTime time,
    required double lat,
    required double lng,
    required String address,
  }) async {
    final data = await _client.post(ApiEndpoints.checkIn, data: {
      'attendance_date': DateFormatter.apiDate(date),
      'check_in': DateFormatter.apiTime(time),
      'check_in_lat': lat,
      'check_in_lng': lng,
      'check_in_address': address,
      'status': 'masuk',
    });
    return AbsenModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<AbsenModel> checkOut({
    required DateTime date,
    required DateTime time,
    required double lat,
    required double lng,
    required String address,
  }) async {
    final data = await _client.post(ApiEndpoints.checkOut, data: {
      'attendance_date': DateFormatter.apiDate(date),
      'check_out': DateFormatter.apiTime(time),
      'check_out_lat': lat,
      'check_out_lng': lng,
      'check_out_location': '$lat, $lng',
      'check_out_address': address,
    });
    return AbsenModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<String> izin({
    required DateTime date,
    required String alasan,
  }) async {
    final res = await _client.raw('POST', ApiEndpoints.izin, data: {
      'date': DateFormatter.apiDate(date),
      'alasan_izin': alasan,
    });
    return (res['message'] ?? 'Izin diajukan') as String;
  }

  /// Absen hari ini. Mengembalikan null bila belum ada.
  Future<AbsenModel?> today({DateTime? date}) async {
    final data = await _client.get(
      ApiEndpoints.absenToday,
      query: {
        'attendance_date': DateFormatter.apiDate(date ?? DateTime.now()),
      },
    );
    if (data == null) return null;
    return AbsenModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<AbsenStatsModel> stats({
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await _client.get(ApiEndpoints.absenStats, query: {
      'start': DateFormatter.apiDate(start),
      'end': DateFormatter.apiDate(end),
    });
    if (data == null) return AbsenStatsModel.empty;
    return AbsenStatsModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<List<AbsenModel>> history() async {
    final data = await _client.get(ApiEndpoints.absenHistory);
    if (data is! List) return [];
    return data
        .map((e) => AbsenModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<String> delete(int id) async {
    final res = await _client.raw('DELETE', ApiEndpoints.deleteAbsen(id));
    return (res['message'] ?? 'Absen dihapus') as String;
  }
}
