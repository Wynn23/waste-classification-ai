import 'package:flutter/material.dart';
import '../../domain/entities/waste_guide_category.dart';
import '../theme/app_theme.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedGroup = 'Semua';

  final List<String> _filterGroups = [
    'Semua',
    'Daur Ulang',
    'Organik',
    'B3 & Khusus',
    'Residu',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = WasteGuideCategory.getCategories();

    final filteredCategories = allCategories.where((cat) {
      final matchesGroup = _selectedGroup == 'Semua' || cat.typeGroup == _selectedGroup;
      if (!matchesGroup) return false;

      if (_searchQuery.trim().isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      final inName = cat.name.toLowerCase().contains(query);
      final inIndo = cat.indoName.toLowerCase().contains(query);
      final inDesc = cat.description.toLowerCase().contains(query);
      final inExamples = cat.examples.any((ex) => ex.toLowerCase().contains(query));
      return inName || inIndo || inDesc || inExamples;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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
                        Text('Indeks material', style: appText(size: 22, weight: FontWeight.w800, letterSpacing: -0.5)),
                        const SizedBox(height: 3),
                        Text(
                          'Dua belas kategori yang dikenali model, lengkap dengan waktu urai dan cara memilah.',
                          style: appText(size: 11, color: AppColors.inkSoft, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppTag(label: '${allCategories.length} kelas', color: AppColors.ink),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: appText(size: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari kategori atau contoh, mis. botol, kardus',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filterGroups.map((group) {
                        final isSelected = _selectedGroup == group;
                        return Padding(
                          padding: const EdgeInsets.only(right: 7.0),
                          child: _FilterChip(
                            label: group,
                            selected: isSelected,
                            onTap: () => setState(() => _selectedGroup = group),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filteredCategories.isEmpty)
                    AppEmptyState(
                      icon: Icons.search_off,
                      title: 'Kategori tidak ditemukan',
                      message: _searchQuery.isEmpty
                          ? 'Belum ada kategori pada grup ini.'
                          : 'Coba kata kunci lain seperti kertas, botol, baterai, atau sayur.',
                    )
                  else
                    ...filteredCategories.map(_buildCategoryCard),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(WasteGuideCategory cat) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: AppPanel(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
            splashColor: AppColors.signal.withAlpha(40),
            highlightColor: AppColors.signal.withAlpha(20),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            iconColor: AppColors.ink,
            collapsedIconColor: AppColors.inkSoft,
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Container(width: 8, height: 40, color: cat.binColor),
            title: Text(
              cat.indoName,
              style: appText(size: 14, weight: FontWeight.w800, height: 1.2),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 3.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      cat.name,
                      style: appText(size: 10, weight: FontWeight.w600, color: AppColors.inkSoft),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    cat.decomposition,
                    style: appText(size: 10, weight: FontWeight.w700, color: AppColors.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  cat.description,
                  style: appText(size: 12, color: AppColors.inkSoft, height: 1.5),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(border: Border.all(color: AppColors.ink.withAlpha(50), width: 1.5)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(width: 8, height: 8, color: cat.binColor),
                        const SizedBox(width: 8),
                        Text('Wadah', style: appText(size: 11, weight: FontWeight.w800, color: AppColors.inkSoft)),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(cat.binColorName, style: appText(size: 12, weight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Contoh barang', style: appText(size: 11, weight: FontWeight.w800, color: AppColors.inkSoft)),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: cat.examples.map((ex) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.ink.withAlpha(45), width: 1.2)),
                    child: Text(ex, style: appText(size: 10, weight: FontWeight.w600)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Cara memilah', style: appText(size: 11, weight: FontWeight.w800, color: AppColors.inkSoft)),
              ),
              const SizedBox(height: 6),
              ...cat.tips.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        color: AppColors.signal,
                        alignment: Alignment.center,
                        child: Text('${entry.key + 1}', style: appText(size: 9, weight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: appText(size: 11, color: AppColors.ink, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ink : AppColors.panel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(border: Border.all(color: AppColors.ink, width: 1.5)),
          child: Text(
            label,
            style: appText(
              size: 11,
              weight: FontWeight.w700,
              color: selected ? AppColors.panel : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
