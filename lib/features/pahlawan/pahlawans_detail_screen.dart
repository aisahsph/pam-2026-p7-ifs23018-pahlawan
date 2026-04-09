// lib/features/pahlawan/pahlawans_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../providers/pahlawan_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';
import '../../data/models/pahlawan_model.dart';

class PahlawansDetailScreen extends StatefulWidget {
  const PahlawansDetailScreen({super.key, required this.pahlawanId});

  /// UUID pahlawan, contoh: "550e8400-e29b-41d4-a716-446655440000"
  final String pahlawanId;

  @override
  State<PahlawansDetailScreen> createState() => _PahlawansDetailScreenState();
}

class _PahlawansDetailScreenState extends State<PahlawansDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PahlawanProvider>().loadPahlawanById(widget.pahlawanId);
    });
  }

  Future<void> _confirmDelete(
      BuildContext context, PahlawanProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pahlawan'),
        content:
        const Text('Apakah kamu yakin ingin menghapus pahlawan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await provider.deletePahlawan(widget.pahlawanId);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pahlawan berhasil dihapus.')),
        );
        context.go(RouteConstants.pahlawans);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PahlawanProvider>(
      builder: (context, provider, _) {
        if (provider.status == PahlawanStatus.loading ||
            provider.status == PahlawanStatus.initial) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Pahlawan',
              showBackButton: true,
            ),
            body: const LoadingWidget(),
          );
        }

        if (provider.status == PahlawanStatus.error) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Pahlawan',
              showBackButton: true,
            ),
            body: AppErrorWidget(
              message: provider.errorMessage,
              onRetry: () => provider.loadPahlawanById(widget.pahlawanId),
            ),
          );
        }

        final pahlawan = provider.selectedPahlawan;
        if (pahlawan == null) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Pahlawan',
              showBackButton: true,
            ),
            body: const Center(child: Text('Data tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: TopAppBarWidget(
            title: pahlawan.nama,
            showBackButton: true,
            menuItems: [
              TopAppBarMenuItem(
                text: 'Edit',
                icon: Icons.edit_outlined,
                onTap: () async {
                  final edited = await context.push<bool>(
                    RouteConstants.pahlawansEdit(pahlawan.id!),
                  );
                  if (edited == true && context.mounted) {
                    provider.loadPahlawanById(widget.pahlawanId);
                  }
                },
              ),
              TopAppBarMenuItem(
                text: 'Hapus',
                icon: Icons.delete_outline,
                isDestructive: true,
                onTap: () => _confirmDelete(context, provider),
              ),
            ],
          ),
          body: _PahlawansDetailBody(pahlawan: pahlawan),
        );
      },
    );
  }
}

class _PahlawansDetailBody extends StatelessWidget {
  const _PahlawansDetailBody({required this.pahlawan});

  final PahlawanModel pahlawan;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Gambar pahlawan dengan shadow dan border radius
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                pahlawan.gambar,
                width: double.infinity,
                height: 280,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 280,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.person,
                    size: 100,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nama pahlawan
          Text(
            pahlawan.nama,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Info cards
          _InfoCard(
            title: 'Asal Daerah',
            content: pahlawan.asalDaerah,
            icon: Icons.location_on,
            color: colorScheme.secondaryContainer,
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Masa Hidup',
            content: pahlawan.masaHidup,
            icon: Icons.calendar_today,
            color: colorScheme.surfaceContainerHighest,
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Perjuangan Utama',
            content: pahlawan.perjuanganUtama,
            icon: Icons.flag,
            color: colorScheme.primaryContainer,
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Deskripsi',
            content: pahlawan.deskripsi,
            icon: Icons.description,
            color: colorScheme.surfaceContainerHighest,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
  });

  final String title;
  final String content;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: color,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colorScheme.primary, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}