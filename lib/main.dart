import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'absensi/app.dart';
import 'absensi/di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi format tanggal lokal Indonesia.
  await initializeDateFormatting('id_ID', null);
  // Registrasi dependency (get_it).
  setupLocator();
  runApp(const AbsensiApp());
}
