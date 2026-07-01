import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/absen.dart';
import '../providers/absen_provider.dart';
import '../widgets/map_view.dart';

class DetailAbsenPage extends StatelessWidget {
  const DetailAbsenPage({super.key, required this.absen});

  final Absen absen;

  Future<void> _delete(BuildContext context) async {
    if (absen.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Absen'),
        content: const Text('Data absensi ini akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final provider = context.read<AbsenProvider>();
    final message = await provider.deleteAbsen(absen.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ?? provider.errorMessage ?? 'Gagal menghapus data.',
        ),
      ),
    );
    if (message != null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final coordinate = absen.firstCoordinate;
    final date = DateTime.tryParse(absen.attendanceDate);
    final dateText = date == null
        ? absen.attendanceDate
        : DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Absen'),
        actions: [
          IconButton(
            tooltip: 'Hapus absen',
            onPressed: absen.id == null ? null : () => _delete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Chip(label: Text(absen.statusLabel)),
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Jam masuk',
                    value: absen.checkInTime ?? '-',
                  ),
                  _DetailRow(
                    label: 'Jam pulang',
                    value: absen.checkOutTime ?? '-',
                  ),
                  _DetailRow(
                    label: 'Alamat masuk',
                    value: absen.checkInAddress ?? '-',
                  ),
                  _DetailRow(
                    label: 'Alamat pulang',
                    value: absen.checkOutAddress ?? '-',
                  ),
                  if (absen.alasanIzin != null)
                    _DetailRow(label: 'Alasan izin', value: absen.alasanIzin!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peta Lokasi',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  MapView(
                    latitude: coordinate?.lat,
                    longitude: coordinate?.lng,
                    markerTitle: 'Lokasi Absen',
                    height: 320,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    coordinate == null
                        ? 'Koordinat tidak tersedia'
                        : '${coordinate.lat}, ${coordinate.lng}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
