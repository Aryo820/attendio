import 'package:absensi/absensi/models/absen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Absen.fromJson', () {
    test('memisahkan tanggal dan jam dari datetime penuh', () {
      final absen = Absen.fromJson({
        'id': 9,
        'check_in': '2025-04-11 02:25:40',
        'check_out': '2025-04-11 02:29:25',
        'status': 'masuk',
      });

      expect(absen.id, 9);
      expect(absen.attendanceDate, '2025-04-11');
      expect(absen.checkInTime, '02:25');
      expect(absen.checkOutTime, '02:29');
      expect(absen.hasCheckedIn, true);
      expect(absen.hasCheckedOut, true);
    });

    test('mengurai koordinat dari check_in_location', () {
      final absen = Absen.fromJson({
        'attendance_date': '2025-04-11',
        'check_in_location': '6.2,106.8',
      });

      expect(absen.checkInLat, 6.2);
      expect(absen.checkInLng, 106.8);
      expect(absen.firstCoordinate, isNotNull);
      expect(absen.firstCoordinate!.lat, 6.2);
    });

    test('status izin menghasilkan label yang benar', () {
      final absen = Absen.fromJson({
        'attendance_date': '2025-04-11',
        'status': 'izin',
        'alasan_izin': 'Sakit',
      });

      expect(absen.isIzin, true);
      expect(absen.statusLabel, 'Izin');
    });
  });

  group('AbsenStats.fromJson', () {
    test('membaca field statistik dengan fallback', () {
      final stats = AbsenStats.fromJson({
        'total_absen': 7,
        'hadir': 6,
        'izin': 1,
        'sudah_absen_hari_ini': true,
      });

      expect(stats.totalAbsen, 7);
      expect(stats.totalMasuk, 6);
      expect(stats.totalIzin, 1);
      expect(stats.sudahAbsenHariIni, true);
    });
  });
}
