import 'package:flutter/material.dart';
import '../models/prediction_result.dart';
import '../models/waste_guide_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem> _items = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() => _isLoading = true);
    final list = await ApiService.getHistory(limit: 50);
    if (mounted) {
      setState(() {
        _items = list;
        _isLoading = false;
      });
    }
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

    if (confirmed == true) {
      setState(() => _isLoading = true);
      final ok = await ApiService.clearHistory();
      if (ok) {
        setState(() => _items = []);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Riwayat berhasil dibersihkan.')),
          );
        }
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _items.where((item) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.className.toLowerCase().contains(q) ||
          item.filename.toLowerCase().contains(q);
    }).toList();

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
                        Text('Riwayat klasifikasi', style: appText(size: 22, weight: FontWeight.w800, letterSpacing: -0.5)),
                        const SizedBox(height: 3),
                        Text(
                          _items.isEmpty
                              ? 'Belum ada hasil tersimpan.'
                              : '${_items.length} hasil tersimpan di server.',
                          style: appText(size: 11, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  if (_items.isNotEmpty)
                    IconButton(
                      onPressed: _clearHistory,
                      icon: const Icon(Icons.delete_outline, color: AppColors.brick, size: 22),
                      tooltip: 'Hapus semua',
                    ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.ink))
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          child: TextField(
                            style: appText(size: 13),
                            onChanged: (val) => setState(() => _searchQuery = val),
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
                                  title: _searchQuery.isEmpty
                                      ? 'Belum ada yang dipindai'
                                      : 'Tidak ada riwayat yang cocok',
                                  message: _searchQuery.isEmpty
                                      ? 'Mulai dari satu foto di tab Pemindai. Setiap hasil otomatis tercatat di sini.'
                                      : 'Coba kata kunci lain seperti plastik, kertas, atau nama file.',
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                                  itemCount: filteredItems.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                                  itemBuilder: (context, index) => _buildRow(filteredItems[index]),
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
                        Text(time, style: appText(size: 10, weight: FontWeight.w600, color: AppColors.inkSoft)),
                        const Spacer(),
                        if (item.username != null && item.username!.isNotEmpty)
                          Text(
                            '@${item.username}',
                            style: appText(size: 10, weight: FontWeight.w800, color: AppColors.ink),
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
