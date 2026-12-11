import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/prediction_result.dart';
import '../../domain/entities/waste_guide_category.dart';
import '../providers/history_provider.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().load();
    });
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus seluruh riwayat?'),
        content: const Text(
          'Seluruh riwayat klasifikasi yang tersimpan di database akan dihapus dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: AppColors.panel,
            ),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    final ok = await context.read<HistoryProvider>().clear();
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Riwayat berhasil dibersihkan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyProvider = context.watch<HistoryProvider>();
    final items = historyProvider.items;
    final filteredItems = historyProvider.filteredItems;
    final isSearching = historyProvider.query.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Riwayat klasifikasi',
                            style: appText(
                                size: 22,
                                weight: FontWeight.w800,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 3),
                        Text(
                          items.isEmpty
                              ? 'Belum ada hasil tersimpan.'
                              : '${items.length} hasil tersimpan di server.',
                          style: appText(size: 11, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    IconButton(
                      onPressed: _clearHistory,
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.brick, size: 22),
                      tooltip: 'Hapus semua',
                    ),
                ],
              ),
            ),
            Expanded(
              child: historyProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.ink))
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          child: TextField(
                            style: appText(size: 13),
                            onChanged: (val) =>
                                context.read<HistoryProvider>().setQuery(val),
                            decoration: const InputDecoration(
                              hintText: 'Cari nama file atau kategori',
                              prefixIcon: Icon(Icons.search, size: 20),
                            ),
                          ),
                        ),
                        Expanded(
                          child: filteredItems.isEmpty
                              ? AppEmptyState(
                                  icon: Icons.receipt_long_outlined,
                                  title: !isSearching
                                      ? 'Belum ada yang dipindai'
                                      : 'Tidak ada riwayat yang cocok',
                                  message: !isSearching
                                      ? 'Mulai dari satu foto di tab Pemindai. Setiap hasil otomatis tercatat di sini.'
                                      : 'Coba kata kunci lain seperti plastik, kertas, atau nama file.',
                                )
                              : RefreshIndicator(
                                  color: AppColors.ink,
                                  backgroundColor: AppColors.panel,
                                  onRefresh: () =>
                                      context.read<HistoryProvider>().load(),
                                  child: ListView.separated(
                                    padding:
                                        const EdgeInsets.fromLTRB(16, 2, 16, 24),
                                    itemCount: filteredItems.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 9),
                                    itemBuilder: (context, index) =>
                                        _buildRow(filteredItems[index]),
                                  ),
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(HistoryItem item) {
    final color = WasteGuideCategory.getColorForClass(item.className);
    final indoName = WasteGuideCategory.getIndoNameForClass(item.className);
    final time = item.timestamp.length > 16
        ? item.timestamp.substring(0, 16).replaceAll('T', ' ')
        : item.timestamp;

    return AppPanel(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            indoName,
                            style: appText(size: 13, weight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.confidencePercentage.toStringAsFixed(1)}%',
                          style: appText(size: 13, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(size: 11, color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(time,
                            style: appText(
                                size: 10,
                                weight: FontWeight.w600,
                                color: AppColors.inkSoft)),
                        const Spacer(),
                        if (item.username != null && item.username!.isNotEmpty)
                          Text(
                            '@${item.username}',
                            style: appText(
                                size: 10,
                                weight: FontWeight.w800,
                                color: AppColors.ink),
                          ),
                      ],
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
}
