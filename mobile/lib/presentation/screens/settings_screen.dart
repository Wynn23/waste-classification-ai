import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/api_config.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _urlController.text = context.read<SettingsProvider>().baseUrl;
      context.read<AuthProvider>().refreshProfile();
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl(String url) async {
    final settings = context.read<SettingsProvider>();
    await settings.saveBaseUrl(url);
    if (!mounted) return;
    setState(() => _urlController.text = settings.baseUrl);
  }

  Future<void> _testConnection() async {
    final settings = context.read<SettingsProvider>();
    final typedUrl = _urlController.text.trim();
    if (typedUrl.isNotEmpty) {
      await settings.saveBaseUrl(typedUrl);
      if (!mounted) return;
      setState(() => _urlController.text = settings.baseUrl);
    } else {
      await settings.testConnection();
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil keluar dari akun.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(canPop ? 4 : 16, 8, 16, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
              ),
              child: Row(
                children: [
                  if (canPop)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 22),
                      tooltip: 'Kembali',
                    )
                  else
                    const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pengaturan',
                            style: appText(
                                size: 22,
                                weight: FontWeight.w800,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 3),
                        Text(
                          'Akun, server, dan info aplikasi',
                          style: appText(size: 11, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _buildAccountPanel(auth),
                  const SizedBox(height: 14),
                  _buildServerPanel(settings),
                  const SizedBox(height: 14),
                  _buildAboutPanel(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountPanel(AuthProvider auth) {
    final profile = auth.profile;
    final name = profile != null
        ? (profile['full_name'] ?? profile['username']!)
        : 'Tamu';
    final subtitle = profile != null
        ? '@${profile['username']}'
        : 'Riwayat dicatat sebagai mode publik';

    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                color: AppColors.ink,
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                  style: appText(
                      size: 18, weight: FontWeight.w800, color: AppColors.panel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: appText(size: 15, weight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: appText(size: 11, color: AppColors.inkSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (profile != null)
            AppSecondaryButton(
              label: 'Keluar dari akun',
              icon: Icons.logout,
              foreground: AppColors.brick,
              onPressed: _logout,
            )
          else
            AppPrimaryButton(
              label: 'Masuk atau daftar',
              icon: Icons.login,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AuthScreen(
                      onAuthSuccess: () {
                        context.read<AuthProvider>().refreshProfile();
                      },
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildServerPanel(SettingsProvider settings) {
    if (_urlController.text.isEmpty && settings.baseUrl.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _urlController.text.isEmpty) {
          _urlController.text = settings.baseUrl;
        }
      });
    }

    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alamat backend', style: appText(size: 15, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            'Tentukan URL server FastAPI tempat model AI dijalankan.',
            style: appText(size: 11, color: AppColors.inkSoft, height: 1.4),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urlController,
            style: appText(size: 13),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _testConnection(),
            decoration: const InputDecoration(
              labelText: 'Base URL',
              hintText: ApiConfig.productionBaseUrl,
            ),
          ),
          const SizedBox(height: 10),
          Text('Preset cepat',
              style: appText(
                  size: 10,
                  weight: FontWeight.w800,
                  color: AppColors.inkSoft)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _presetChip('Cloud (Railway)', ApiConfig.productionBaseUrl),
              _presetChip('Emulator Android', 'http://10.0.2.2:8000'),
              _presetChip('Localhost', 'http://127.0.0.1:8000'),
              _presetChip('Wi-Fi LAN', 'http://192.168.1.100:8000'),
            ],
          ),
          const SizedBox(height: 14),
          AppPrimaryButton(
            label: 'Uji koneksi server',
            icon: Icons.wifi_tethering,
            loading: settings.isTesting,
            onPressed: settings.isTesting ? null : _testConnection,
          ),
          if (settings.testResult != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.panel,
                border: Border.all(
                  color: settings.isTestSuccess ? AppColors.organic : AppColors.brick,
                  width: 2,
                ),
              ),
              child: Text(
                settings.testResult!,
                style: appText(
                  size: 11,
                  weight: FontWeight.w700,
                  color: settings.isTestSuccess ? AppColors.organic : AppColors.brick,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _presetChip(String label, String url) {
    return Material(
      color: AppColors.panel,
      child: InkWell(
        onTap: () => _saveUrl(url),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration:
              BoxDecoration(border: Border.all(color: AppColors.ink, width: 1.5)),
          child: Text(label, style: appText(size: 10, weight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildAboutPanel() {
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tentang WasteAI', style: appText(size: 15, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'WasteAI menghubungkan kamera ponsel dengan model deep learning TensorFlow/Keras untuk mengenali dua belas kategori sampah secara real-time.',
            style: appText(size: 11, color: AppColors.inkSoft, height: 1.5),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Versi aplikasi',
                  style: appText(size: 11, color: AppColors.inkSoft)),
              Text('v1.0.1', style: appText(size: 11, weight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
