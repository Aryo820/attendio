import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/absen.dart';
import '../providers/absen_provider.dart';
import '../providers/auth_provider.dart';
import '../services/location_service.dart';
import '../utils/theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/map_view.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final absen = context.read<AbsenProvider>();
      absen.loadDashboard();
      absen.updateCurrentLocation().catchError((Object error) {
        if (mounted && error is LocationFailure) {
          _showLocationError(error);
        }
      });
    });
  }

  Future<void> _runAttendance(Future<String?> Function() action) async {
    final message = await action();
    if (!mounted) return;

    final absen = context.read<AbsenProvider>();
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(absen.errorMessage ?? 'Aksi absensi gagal.')),
      );
    }
  }

  void _showLocationError(LocationFailure error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.message),
        action: error.openSettings
            ? SnackBarAction(
                label: 'Pengaturan',
                onPressed: () {
                  Geolocator.openLocationSettings();
                  Geolocator.openAppSettings();
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final absen = context.watch<AbsenProvider>();
    final now = DateTime.now();
    final dateText = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).pushNamed('/history'),
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: absen.loadDashboard,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            final content = [
              _HeaderCard(
                name: auth.user?.name ?? 'Peserta',
                dateText: dateText,
                today: absen.todayAbsen,
              ),
              _StatsGrid(stats: absen.stats),
              _AttendanceActions(
                today: absen.todayAbsen,
                isLoading: absen.isLoading,
                onCheckIn: () => _runAttendance(absen.checkIn),
                onCheckOut: () => _runAttendance(absen.checkOut),
              ),
              _LocationCard(
                position: absen.position,
                address: absen.currentAddress,
                onRefresh: () async {
                  try {
                    await absen.updateCurrentLocation();
                  } on LocationFailure catch (error) {
                    if (context.mounted) _showLocationError(error);
                  }
                },
              ),
            ];

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (absen.errorMessage != null)
                  _ErrorBanner(message: absen.errorMessage!),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: content
                              .take(3)
                              .map(
                                (widget) => Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: widget,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: content.last),
                    ],
                  )
                else
                  ...content.map(
                    (widget) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: widget,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.name,
    required this.dateText,
    required this.today,
  });

  final String name;
  final String dateText;
  final Absen? today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat datang, $name',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dateText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _statusText(today),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusText(Absen? today) {
    if (today == null) return 'Belum Absen';
    if (today.isIzin) return 'Izin: ${today.alasanIzin ?? '-'}';
    if (today.hasCheckedOut) {
      return 'Sudah Absen Pulang (jam: ${today.checkOutTime})';
    }
    if (today.hasCheckedIn) {
      return 'Sudah Absen Masuk (jam: ${today.checkInTime})';
    }
    return 'Belum Absen';
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final AbsenStats stats;

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem(
        'Hadir',
        stats.totalMasuk,
        Icons.check_circle_outline,
        AppTheme.success,
      ),
      _StatItem('Telat', stats.totalTelat, Icons.schedule, AppTheme.warning),
      _StatItem(
        'Izin',
        stats.totalIzin,
        Icons.event_busy_outlined,
        AppTheme.primary,
      ),
      _StatItem(
        'Alpha',
        stats.totalAlpha,
        Icons.cancel_outlined,
        AppTheme.danger,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 102,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => _StatCard(item: items[index]),
        );
      },
    );
  }
}

class _StatItem {
  const _StatItem(this.label, this.value, this.icon, this.color);

  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});

  final _StatItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(item.icon, color: item.color),
            Text(
              item.value.toString(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceActions extends StatelessWidget {
  const _AttendanceActions({
    required this.today,
    required this.isLoading,
    required this.onCheckIn,
    required this.onCheckOut,
  });

  final Absen? today;
  final bool isLoading;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;

  @override
  Widget build(BuildContext context) {
    final checkedIn = today?.hasCheckedIn ?? false;
    final checkedOut = today?.hasCheckedOut ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Absensi Hari Ini',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 210,
                  child: CustomButton(
                    label: 'Absen Masuk',
                    icon: Icons.login,
                    isLoading: isLoading,
                    onPressed: checkedIn ? null : onCheckIn,
                  ),
                ),
                SizedBox(
                  width: 210,
                  child: CustomButton(
                    label: 'Absen Pulang',
                    icon: Icons.logout,
                    isOutlined: true,
                    isLoading: isLoading,
                    onPressed: checkedIn && !checkedOut ? onCheckOut : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.position,
    required this.address,
    required this.onRefresh,
  });

  final Position? position;
  final String? address;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Lokasi Saat Ini',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Perbarui lokasi',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MapView(
              latitude: position?.latitude,
              longitude: position?.longitude,
              markerTitle: 'Lokasi Anda',
              height: 260,
            ),
            const SizedBox(height: 12),
            Text(
              address ?? 'Lokasi belum diambil',
              style: theme.textTheme.bodyMedium,
            ),
            if (position != null) ...[
              const SizedBox(height: 4),
              Text(
                '${position!.latitude}, ${position!.longitude}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: theme.colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
