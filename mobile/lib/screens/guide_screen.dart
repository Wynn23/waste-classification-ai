import 'package:flutter/material.dart';
import '../models/waste_guide_model.dart';
import '../widgets/glass_card.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = WasteGuideCategory.getCategories();

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0B1120),
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1E3A5F),
                      Color(0xFF0B1120),
                    ],
                  ),
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                    ).createShader(bounds),
                    child: const Icon(Icons.menu_book, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Panduan Pemilahan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = categories[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: GlassCard(
                      borderColor: cat.binColor.withAlpha(30),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                          expansionTileTheme: const ExpansionTileThemeData(
                            iconColor: Color(0xFF94A3B8),
                            collapsedIconColor: Color(0xFF64748B),
                          ),
                        ),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: const EdgeInsets.only(top: 10),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  cat.binColor.withAlpha(30),
                                  cat.binColor.withAlpha(10),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cat.binColor.withAlpha(50)),
                            ),
                            child: Center(
                              child: Text(cat.icon, style: const TextStyle(fontSize: 24)),
                            ),
                          ),
                          title: Text(
                            cat.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: cat.binColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: cat.binColor.withAlpha(80),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                cat.binColorName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cat.binColor,
                                ),
                              ),
                            ],
                          ),
                          children: [
                            Text(
                              cat.description,
                              style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1), height: 1.5),
                            ),
                            const SizedBox(height: 12),

                            // Decomposition Time
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E3348),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withAlpha(8)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.timer_outlined, size: 16, color: cat.binColor),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Waktu Penguraian: ',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFCBD5E1)),
                                  ),
                                  Expanded(
                                    child: Text(
                                      cat.decomposition,
                                      style: TextStyle(fontSize: 12, color: cat.binColor, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Examples
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Contoh Barang:',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: cat.examples
                                  .map(
                                    (ex) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: cat.binColor.withAlpha(15),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: cat.binColor.withAlpha(30)),
                                      ),
                                      child: Text(
                                        ex,
                                        style: TextStyle(fontSize: 11, color: cat.binColor, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 12),

                            // Tips 3R
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Panduan Pengelolaan (3R):',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...cat.tips.map(
                              (tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 6.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 3),
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: cat.binColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        tip,
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: categories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
