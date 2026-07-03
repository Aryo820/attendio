import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/absen_model.dart';
import '../../../data/repositories/absen_repository.dart';
import '../../../core/utils/location_helper.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';
import '../../absen/cubit/absen_cubit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AbsenCubit(getIt<AbsenRepository>(), getIt<LocationHelper>())..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _confirmAndRun(
    BuildContext context,
    String title,
    Future<AbsenActionResult> Function() action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text('Lanjutkan $title sekarang? Lokasi Anda akan direkam.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final result = await action();
    if (context.mounted) {
      showSnack(context, result.message, error: !result.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AbsenCubit, AbsenState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading && state.today == null) {
            return const LoadingView();
          }
          if (state.status == LoadStatus.failure) {
            return ErrorView(
              message: state.error ?? 'Gagal memuat data',
              onRetry: () => context.read<AbsenCubit>().load(),
            );
          }
          final cubit = context.read<AbsenCubit>();
          return RefreshIndicator(
            onRefresh: () => cubit.load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _DateHeader(),
                const SizedBox(height: 16),
                _TodayCard(today: state.today),
                const SizedBox(height: 16),
                _StatsRow(state: state),
                const SizedBox(height: 20),
                _ActionButtons(
                  state: state,
                  onCheckIn: () => _confirmAndRun(
                      context, 'Check In', () => cubit.checkIn()),
                  onCheckOut: () => _confirmAndRun(
                      context, 'Check Out', () => cubit.checkOut()),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.izin),
                  icon: const Icon(Icons.event_busy),
                  label: const Text('Ajukan Izin'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      DateFormatter.displayDate(DateTime.now()),
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final AbsenModel? today;
  const _TodayCard({this.today});

  @override
  Widget build(BuildContext context) {
    final t = today;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Absen Hari Ini',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (t == null)
              const Text('Anda belum melakukan absen hari ini.',
                  style: TextStyle(color: Colors.grey))
            else if (t.isIzin)
              Row(children: [
                const Icon(Icons.info_outline, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(child: Text('Izin: ${t.alasanIzin ?? '-'}')),
              ])
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _TimeItem(
                      label: 'Masuk',
                      time: t.checkInTime,
                      icon: Icons.login,
                      color: Colors.green),
                  _TimeItem(
                      label: 'Keluar',
                      time: t.checkOutTime,
                      icon: Icons.logout,
                      color: Colors.red),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeItem extends StatelessWidget {
  final String label;
  final String? time;
  final IconData icon;
  final Color color;
  const _TimeItem(
      {required this.label,
      required this.time,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(time?.isNotEmpty == true ? time! : '--:--',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AbsenState state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.stats;
    return Row(
      children: [
        _StatCard(label: 'Total', value: s.totalAbsen, color: Colors.blue),
        const SizedBox(width: 12),
        _StatCard(label: 'Masuk', value: s.totalMasuk, color: Colors.green),
        const SizedBox(width: 12),
        _StatCard(label: 'Izin', value: s.totalIzin, color: Colors.orange),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text('$value',
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final AbsenState state;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  const _ActionButtons(
      {required this.state,
      required this.onCheckIn,
      required this.onCheckOut});

  @override
  Widget build(BuildContext context) {
    final today = state.today;
    final sudahCheckIn = today?.sudahCheckIn ?? false;
    final sudahCheckOut = today?.sudahCheckOut ?? false;
    final izin = today?.isIzin ?? false;
    final busy = state.submitting;

    if (izin) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('Anda mengajukan izin hari ini.')),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: (busy || sudahCheckIn) ? null : onCheckIn,
            icon: const Icon(Icons.login),
            label: Text(sudahCheckIn ? 'Sudah Check In' : 'Check In'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: (busy || !sudahCheckIn || sudahCheckOut)
                ? null
                : onCheckOut,
            icon: const Icon(Icons.logout),
            label: Text(sudahCheckOut ? 'Sudah Check Out' : 'Check Out'),
          ),
        ),
      ],
    );
  }
}
