import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onStateChange;

  const SettingsScreen({super.key, required this.onStateChange});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  bool _isTesting = false;
  String? _testResult;
  bool _isTestSuccess = false;
  Map<String, String>? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final url = await StorageService.getBaseUrl();
    final profile = await StorageService.getUserProfile();
    if (!mounted) return;
    setState(() {
      _urlController.text = url;
      _userProfile = profile;
    });
  }

  Future<void> _saveUrl(String url) async {
    await StorageService.setBaseUrl(url);
    setState(() => _urlController.text = url);
    _testConnection();
    widget.onStateChange();
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    await StorageService.setBaseUrl(_urlController.text.trim());
    final res = await ApiService.checkHealth();

    if (!mounted) return;
    setState(() {
      _isTesting = false;
      _isTestSuccess = res['online'] == true;
      _testResult = _isTestSuccess
          ? 'Terhubung ke FastAPI (${res['message']})'
          : 'Gagal terhubung: ${res['message']}';
    });

    widget.onStateChange();
  }

  Future<void> _logout() async {
    await StorageService.clearSession();
    await _loadSettings();
    widget.onStateChange();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil keluar dari akun.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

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
                        Text('Pengaturan', style: appText(size: 22, weight: FontWeight.w800, letterSpacing: -0.5)),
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
                  _buildAccountPanel(),
                  const SizedBox(height: 14),
                  _buildServerPanel(),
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

  Widget _buildAccountPanel() {
    final name = _userProfile != null
        ? (_userProfile!['full_name'] ?? _userProfile!['username']!)
        : 'Tamu';
    final subtitle = _userProfile != null
        ? '@${_userProfile!['username']}'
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
                  style: appText(size: 18, weight: FontWeight.w800, color: AppColors.panel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: appText(size: 15, weight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: appText(size: 11, color: AppColors.inkSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_userProfile != null)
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
                        _loadSettings();
                        widget.onStateChange();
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

  Widget _buildServerPanel() {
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
            decoration: const InputDecoration(
              labelText: 'Base URL',
              hintText: 'http://10.0.2.2:8000',
            ),
          ),
          const SizedBox(height: 10),
          Text('Preset cepat', style: appText(size: 10, weight: FontWeight.w800, color: AppColors.inkSoft)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _presetChip('Emulator Android', 'http://10.0.2.2:8000'),
              _presetChip('Localhost', 'http://127.0.0.1:8000'),
              _presetChip('Wi-Fi LAN', 'http://192.168.1.100:8000'),
            ],
          ),
          const SizedBox(height: 14),
          AppPrimaryButton(
            label: 'Uji koneksi server',
            icon: Icons.wifi_tethering,
            loading: _isTesting,
            onPressed: _isTesting ? null : _testConnection,
          ),
          if (_testResult != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.panel,
                border: Border.all(
                  color: _isTestSuccess ? AppColors.organic : AppColors.brick,
                  width: 2,
                ),
              ),
              child: Text(
                _testResult!,
                style: appText(
                  size: 11,
                  weight: FontWeight.w700,
                  color: _isTestSuccess ? AppColors.organic : AppColors.brick,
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
          decoration: BoxDecoration(border: Border.all(color: AppColors.ink, width: 1.5)),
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
              Text('Versi aplikasi', style: appText(size: 11, color: AppColors.inkSoft)),
              Text('v1.0.0', style: appText(size: 11, weight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
