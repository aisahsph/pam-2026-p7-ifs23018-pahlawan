// lib/features/pahlawan/pahlawans_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../data/models/pahlawan_model.dart';
import '../../providers/pahlawan_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class PahlawansScreen extends StatefulWidget {
  const PahlawansScreen({super.key});

  @override
  State<PahlawansScreen> createState() => _PahlawansScreenState();
}

class _PahlawansScreenState extends State<PahlawansScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data saat pertama kali layar dibuka
    // Menggunakan addPostFrameCallback agar tidak rebuild saat build berjalan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PahlawanProvider>().loadPahlawans();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PahlawanProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: TopAppBarWidget(
            title: 'Pahlawan Nasional',
            withSearch: true,
            searchQuery: provider.searchQuery,
            onSearchQueryChange: provider.updateSearchQuery,
          ),
          body: _buildBody(provider),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final added =
              await context.push<bool>(RouteConstants.pahlawansAdd);
              if (added == true && context.mounted) {
                provider.loadPahlawans();
              }
            },
            tooltip: 'Tambah Pahlawan',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(PahlawanProvider provider) {
    return switch (provider.status) {
      PahlawanStatus.loading || PahlawanStatus.initial => const LoadingWidget(),
      PahlawanStatus.error => AppErrorWidget(
        message: provider.errorMessage,
        onRetry: () => provider.loadPahlawans(),
      ),
      PahlawanStatus.success => _PahlawansBody(
        pahlawans: provider.pahlawans,
        onOpen: (id) => context.go(RouteConstants.pahlawansDetail(id)),
      ),
    };
  }
}

class _PahlawansBody extends StatelessWidget {
  const _PahlawansBody({required this.pahlawans, required this.onOpen});

  final List<PahlawanModel> pahlawans;
  final ValueChanged<String> onOpen; // ID bertipe String (UUID)

  @override
  Widget build(BuildContext context) {
    if (pahlawans.isEmpty) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tidak ada data pahlawan!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PahlawanProvider>().loadPahlawans(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pahlawans.length,
        itemBuilder: (context, index) {
          return _PahlawanItemCard(
            pahlawan: pahlawans[index],
            onOpen: onOpen,
          );
        },
      ),
    );
  }
}

class _PahlawanItemCard extends StatelessWidget {
  const _PahlawanItemCard({required this.pahlawan, required this.onOpen});

  final PahlawanModel pahlawan;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(pahlawan.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Gambar pahlawan
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  pahlawan.gambar,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.person, color: colorScheme.primary),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 70,
                      height: 70,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Nama dan info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pahlawan.nama,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pahlawan.asalDaerah} • ${pahlawan.masaHidup}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Icon arrow
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}