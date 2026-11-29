import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToHistory;
  final VoidCallback onNavigateToGuide;

  const HomeScreen({
    super.key,
    required this.onNavigateToHistory,
    required this.onNavigateToGuide,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Uint8List? _selectedImageBytes;
  String _selectedImageName = 'waste.jpg';
  bool _isLoading = false;
  String? _errorMessage;
  bool _isBackendOnline = false;
  Map<String, String>? _userProfile;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final health = await ApiService.checkHealth();
    final profile = await StorageService.getUserProfile();
    if (mounted) {
      setState(() {
        _isBackendOnline = health['online'] == true;
        _userProfile = profile;
      });
    }
  }

  bool get _isCameraSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  void _showCameraNotSupportedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kamera tidak tersedia'),
        content: const Text(
          'Kamera hanya dapat digunakan pada perangkat Android atau iOS.\n\n'
          'Di desktop (Windows/macOS/Linux), gunakan tombol Galeri untuk memilih file gambar dari komputer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _pickImage(ImageSource.gallery);
            },
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: const Text('Pilih dari galeri'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera && !_isCameraSupported) {
      _showCameraNotSupportedDialog();
      return;
    }

    setState(() => _errorMessage = null);
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 90,
      );

      if (pickedFile != null) {
        if (!kIsWeb && _isCameraSupported) {
          await _cropImage(pickedFile);
        } else {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _selectedImageBytes = bytes;
            _selectedImageName = pickedFile.name;
          });
        }
      }
    } catch (e) {
      setState(() => _errorMessage = 'Gagal mengambil gambar: $e');
    }
  }

  Future<void> _cropImage(XFile pickedFile) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Pangkas sampah',
            toolbarColor: AppColors.ink,
            toolbarWidgetColor: AppColors.panel,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
          IOSUiSettings(
            title: 'Pangkas sampah',
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
            ],
          ),
        ],
      );

      if (cropped != null) {
        final bytes = await cropped.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = pickedFile.name;
        });
      } else {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = pickedFile.name;
        });
      }
    } catch (_) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = pickedFile.name;
      });
    }
  }

  Future<void> _generateSampleImage(String label, String classId, Color color, String emoji) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 400, 400));

      final bgPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          const Offset(400, 400),
          [AppColors.ink, color.withAlpha(150)],
        );
      canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 400), bgPaint);

      final circlePaint = Paint()
        ..color = color.withAlpha(60)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(const Offset(200, 175), 110, circlePaint);

      final borderPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawCircle(const Offset(200, 175), 110, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(text: emoji, style: const TextStyle(fontSize: 82)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(200 - textPainter.width / 2, 175 - textPainter.height / 2));

      final labelPainter = TextPainter(
        text: TextSpan(
          text: label.toUpperCase(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.panel,
            letterSpacing: 1.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(canvas, Offset(200 - labelPainter.width / 2, 315));

      final picture = recorder.endRecording();
      final img = await picture.toImage(400, 400);
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      setState(() {
        _selectedImageBytes = pngBytes;
        _selectedImageName = 'sample_${classId.toLowerCase()}.png';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal membuat sampel: $e';
      });
    }
  }

  Future<void> _classifyImage() async {
    if (_selectedImageBytes == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService.predictWaste(
        _selectedImageBytes!,
        filename: _selectedImageName,
      );
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              result: result,
              imageBytes: _selectedImageBytes,
              onScanAgain: () {
                setState(() => _selectedImageBytes = null);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(onStateChange: _refreshStatus),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshStatus,
                color: AppColors.ink,
                backgroundColor: AppColors.panel,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  children: [
                    if (_userProfile != null) ...[
                      _buildGreeting(),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      'Pilah sampah tanpa menebak.',
                      style: appText(size: 31, weight: FontWeight.w800, height: 0.98, letterSpacing: -1.2),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Foto satu barang. Model mengenali materialnya dari dua belas kategori, menunjukkan wadah yang benar, dan mencatat hasilnya ke riwayat.',
                      style: appText(size: 13, color: AppColors.inkSoft, height: 1.55),
                    ),
                    const SizedBox(height: 18),
                    _buildTray(),
                    const SizedBox(height: 18),
                    _buildSamples(),
                    const SizedBox(height: 18),
                    _buildQuickLinks(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: const BoxDecoration(
        color: AppColors.concrete,
        border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            color: AppColors.ink,
            child: const Icon(Icons.recycling, color: AppColors.signal, size: 20),
          ),
          const SizedBox(width: 10),
          Text('WASTEAI', style: appText(size: 16, weight: FontWeight.w800, letterSpacing: -0.2)),
          const Spacer(),
          AppStatusBadge(
            online: _isBackendOnline,
            label: _isBackendOnline ? 'Online' : 'Offline',
          ),
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined, size: 22),
            tooltip: 'Pengaturan',
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    final fullName = _userProfile!['full_name'] ?? '';
    final name = fullName.isNotEmpty ? fullName : (_userProfile!['username'] ?? '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.signal.withAlpha(45),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 18, color: AppColors.ink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Halo, $name. Siap memilah hari ini?',
              style: appText(size: 12, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTray() {
    return AppPanel(
      padding: EdgeInsets.zero,
      hardShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
            ),
            child: Row(
              children: [
                Text('Baki pemindaian', style: appText(size: 14, weight: FontWeight.w800)),
                const Spacer(),
                Text('JPG, PNG, WEBP', style: appText(size: 10, weight: FontWeight.w700, color: AppColors.inkSoft)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildDropZone(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Kamera',
                        icon: Icons.photo_camera_outlined,
                        onPressed: () => _pickImage(ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Galeri',
                        icon: Icons.photo_library_outlined,
                        onPressed: () => _pickImage(ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppPrimaryButton(
                  label: _isLoading ? 'Menganalisis…' : 'Klasifikasi sampah',
                  icon: Icons.center_focus_strong,
                  loading: _isLoading,
                  onPressed: (_selectedImageBytes != null && !_isLoading) ? _classifyImage : null,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      border: Border.all(color: AppColors.brick, width: 2),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.brick, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: appText(size: 12, color: AppColors.brick, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropZone() {
    if (_selectedImageBytes != null) {
      return Stack(
        children: [
          Container(
            height: 230,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.ink,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Image.memory(_selectedImageBytes!, fit: BoxFit.contain),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: AppColors.ink.withAlpha(150),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.signal),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Menganalisis citra…',
                      style: appText(size: 12, weight: FontWeight.w700, color: AppColors.panel),
                    ),
                  ],
                ),
              ),
            ),
          if (!_isLoading)
            Positioned(
              top: 6,
              right: 6,
              child: Material(
                color: AppColors.ink,
                child: InkWell(
                  onTap: () => setState(() => _selectedImageBytes = null),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.close, size: 18, color: AppColors.panel),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 6,
            bottom: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              color: AppColors.ink.withAlpha(220),
              child: Text(
                _selectedImageName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(size: 10, weight: FontWeight.w600, color: AppColors.panel),
              ),
            ),
          ),
        ],
      );
    }

    return Material(
      color: AppColors.concrete.withAlpha(120),
      child: InkWell(
        onTap: () => _pickImage(ImageSource.gallery),
        splashColor: AppColors.signal.withAlpha(60),
        child: Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(border: Border.all(color: AppColors.line, width: 2)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: const Icon(Icons.center_focus_strong, size: 26, color: AppColors.ink),
              ),
              const SizedBox(height: 12),
              Text('Letakkan foto sampah di sini', style: appText(size: 14, weight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                'Ketuk untuk memilih dari galeri',
                style: appText(size: 11, color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSamples() {
    final samples = <List<String>>[
      ['Plastik', 'plastic', '🟡'],
      ['Organik', 'biological', '🍏'],
      ['Kardus', 'cardboard', '📦'],
      ['Kertas', 'paper', '📄'],
      ['Logam', 'metal', '🥫'],
      ['Baterai', 'battery', '🔋'],
      ['Pakaian', 'clothes', '👕'],
      ['Sepatu', 'shoes', '👟'],
      ['Kaca bening', 'white-glass', '🔷'],
      ['Kaca cokelat', 'brown-glass', '🍾'],
      ['Kaca hijau', 'green-glass', '🟢'],
      ['Residu', 'trash', '🗑️'],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Coba dengan contoh', style: appText(size: 11, weight: FontWeight.w800, color: AppColors.inkSoft)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: samples.map((s) {
            final color = _materialColor(s[1]);
            return Material(
              color: AppColors.panel,
              child: InkWell(
                onTap: () => _generateSampleImage(s[0], s[1], color, s[2]),
                splashColor: color.withAlpha(50),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  decoration: BoxDecoration(border: Border.all(color: AppColors.ink.withAlpha(40), width: 1.5)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 9, height: 9, color: color),
                      const SizedBox(width: 6),
                      Text(s[0], style: appText(size: 11, weight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _materialColor(String className) {
    switch (className) {
      case 'battery':
        return const Color(0xFFB93B25);
      case 'biological':
        return const Color(0xFF2E7D4F);
      case 'brown-glass':
        return const Color(0xFF6B4423);
      case 'cardboard':
        return const Color(0xFFB4701E);
      case 'clothes':
        return const Color(0xFFA83E6B);
      case 'green-glass':
        return const Color(0xFF3B7A3B);
      case 'metal':
        return const Color(0xFF5E6A66);
      case 'paper':
        return const Color(0xFF2F6FB0);
      case 'plastic':
        return const Color(0xFFC98A00);
      case 'shoes':
        return const Color(0xFF6B4FA0);
      case 'trash':
        return const Color(0xFF4A4F4C);
      case 'white-glass':
        return const Color(0xFF1F7F7D);
      default:
        return AppColors.metal;
    }
  }

  Widget _buildQuickLinks() {
    return Row(
      children: [
        Expanded(
          child: AppPanel(
            padding: const EdgeInsets.all(14),
            onTap: widget.onNavigateToGuide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.menu_book_outlined, size: 24, color: AppColors.ink),
                const SizedBox(height: 10),
                Text('Panduan kategori', style: appText(size: 13, weight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(
                  'Contoh, waktu urai, dan tips memilah',
                  style: appText(size: 11, color: AppColors.inkSoft, height: 1.35),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppPanel(
            padding: const EdgeInsets.all(14),
            onTap: widget.onNavigateToHistory,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.history, size: 24, color: AppColors.ink),
                const SizedBox(height: 10),
                Text('Riwayat pemilahan', style: appText(size: 13, weight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(
                  'Semua hasil klasifikasi tersimpan',
                  style: appText(size: 11, color: AppColors.inkSoft, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
