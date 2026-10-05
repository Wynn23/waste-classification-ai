import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/glass_card.dart';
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

    setState(() {
      _isTesting = false;
      _isTestSuccess = res['online'] == true;
      if (_isTestSuccess) {
        _testResult = '✅ Terhubung ke FastAPI (${res['message']})';
      } else {
        _testResult = '❌ Gagal terhubung: ${res['message']}';
      }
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
    const primaryColor = Color(0xFF059669);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Pengaturan & Server',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Account Status Card
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: primaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _userProfile != null
                                ? (_userProfile!['full_name'] ?? _userProfile!['username']!)
                                : 'Tamu (Belum Masuk)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            _userProfile != null
                                ? '@${_userProfile!['username']} (${_userProfile!['email']})'
                                : 'Riwayat dicatat sebagai mode publik',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_userProfile != null)
                  OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, size: 18, color: Color(0xFFEF4444)),
                    label: const Text('Keluar dari Akun', style: TextStyle(color: Color(0xFFEF4444))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  )
                else
                  ElevatedButton.icon(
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
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Masuk / Daftar Akun'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Server Connection Card
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.dns_outlined, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'Alamat IP Backend Server',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tentukan URL server FastAPI tempat model AI dijalankan:',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    labelText: 'Backend Base URL',
                    hintText: 'http://10.0.2.2:8000',
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Preset Buttons
                const Text(
                  'Preset Cepat:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Android Emulator (10.0.2.2)', style: TextStyle(fontSize: 11)),
                      onPressed: () => _saveUrl('http://10.0.2.2:8000'),
                    ),
                    ActionChip(
                      label: const Text('Localhost (127.0.0.1)', style: TextStyle(fontSize: 11)),
                      onPressed: () => _saveUrl('http://127.0.0.1:8000'),
                    ),
                    ActionChip(
                      label: const Text('Wi-Fi LAN (192.168.1.100)', style: TextStyle(fontSize: 11)),
                      onPressed: () => _saveUrl('http://192.168.1.100:8000'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Test Connection Button
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isTesting ? null : _testConnection,
                        icon: _isTesting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.wifi_tethering, size: 18),
                        label: const Text('Uji Koneksi Server'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),

                if (_testResult != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _isTestSuccess ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _isTestSuccess ? const Color(0xFFA7F3D0) : const Color(0xFFFCA5A5),
                      ),
                    ),
                    child: Text(
                      _testResult!,
                      style: TextStyle(
                        fontSize: 12,
                        color: _isTestSuccess ? const Color(0xFF047857) : const Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // App Info
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tentang WasteAI Mobile',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                const Text(
                  'WasteAI Mobile menghubungkan kamera smartphone dengan model Deep Learning TensorFlow/Keras untuk klasifikasi 6 jenis sampah secara real-time demi kelestarian lingkungan.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                ),
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 6),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Versi Aplikasi', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text('v1.0.0 (Semester 7 Tubes)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
