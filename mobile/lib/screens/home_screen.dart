import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/glass_card.dart';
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

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Uint8List? _selectedImageBytes;
  String _selectedImageName = 'waste.jpg';
  bool _isLoading = false;
  String? _errorMessage;
  bool _isBackendOnline = false;
  Map<String, String>? _userProfile;

  final ImagePicker _picker = ImagePicker();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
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

  /// Cek apakah platform mendukung kamera
  bool get _isCameraSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Menampilkan dialog info jika kamera tidak tersedia
  void _showCameraNotSupportedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2940),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF06B6D4), size: 24),
            SizedBox(width: 10),
            Text('Kamera Tidak Tersedia', style: TextStyle(fontSize: 17, color: Colors.white)),
          ],
        ),
        content: const Text(
          'Kamera hanya dapat digunakan pada perangkat Android atau iOS.\n\n'
          'Pada platform desktop (Windows/macOS/Linux), gunakan tombol "Galeri" untuk memilih file gambar dari komputer.',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _pickImage(ImageSource.gallery);
            },
            icon: const Icon(Icons.photo_library, size: 18),
            label: const Text('Pilih dari Galeri'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  /// Memilih gambar dari Kamera atau Galeri
  Future<void> _pickImage(ImageSource source) async {
    // Jika user memilih kamera tapi platform tidak support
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

  /// Fitur Cropping Gambar
  Future<void> _cropImage(XFile pickedFile) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Pangkas Sampah',
            toolbarColor: const Color(0xFF059669),
            toolbarWidgetColor: Colors.white,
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
            title: 'Pangkas Sampah',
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

  /// Menghasilkan sampel gambar uji coba cepat untuk kemudahan pengujian
  Future<void> _generateSampleImage(String label, Color color) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 400, 400));

      final paint = Paint()..color = color;
      canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 400), paint);

      // Gambar detail bentuk di kanvas
      final centerPaint = Paint()..color = Colors.white.withAlpha(200);
      canvas.drawCircle(const Offset(200, 200), 120, centerPaint);

      final picture = recorder.endRecording();
      final img = await picture.toImage(400, 400);
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      setState(() {
        _selectedImageBytes = pngBytes;
        _selectedImageName = 'sample_${label.toLowerCase()}.png';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal membuat sampel: $e';
      });
    }
  }

  /// Mengirim gambar terpilih ke FastAPI backend untuk klasifikasi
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

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF059669);
    const darkBg = Color(0xFF0B1120);

    return Scaffold(
      backgroundColor: darkBg,
      body: RefreshIndicator(
        onRefresh: _refreshStatus,
        color: primaryColor,
        backgroundColor: const Color(0xFF1A2940),
        child: CustomScrollView(
          slivers: [
            // Gradient App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFF0B1120),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF064E3B),
                        Color(0xFF0B1120),
                      ],
                    ),
                  ),
                ),
                titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withAlpha(80),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Text('🌱', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WasteAI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Deteksi Sampah Berbasis AI',
                          style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                // Backend Status Badge
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _isBackendOnline
                        ? const Color(0xFF059669).withAlpha(30)
                        : const Color(0xFFEF4444).withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isBackendOnline
                          ? const Color(0xFF059669).withAlpha(80)
                          : const Color(0xFFEF4444).withAlpha(80),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _isBackendOnline ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isBackendOnline ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                                  .withAlpha(120),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isBackendOnline ? 'Online' : 'Offline',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _isBackendOnline ? const Color(0xFF10B981) : const Color(0xFFFCA5A5),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.settings_outlined, color: Colors.white.withAlpha(160)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsScreen(onStateChange: _refreshStatus),
                      ),
                    );
                  },
                ),
              ],
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // User Greeting Banner
                  if (_userProfile != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            primaryColor.withAlpha(20),
                            const Color(0xFF06B6D4).withAlpha(10),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: primaryColor.withAlpha(40)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: primaryColor.withAlpha(30),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person, color: primaryColor, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Halo, ${_userProfile!['full_name'] ?? _userProfile!['username']}! 👋',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFD1FAE5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Main Scanner Card — Hero Area
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (_selectedImageBytes != null) ...[
                          // Preview of selected / cropped image
                          Stack(
                            alignment: Alignment.topRight,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.memory(
                                  _selectedImageBytes!,
                                  height: 250,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Overlay gradient at bottom
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withAlpha(120),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(150),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                                  tooltip: 'Hapus',
                                  onPressed: () => setState(() => _selectedImageBytes = null),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ] else ...[
                          // Animated Upload Placeholder
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _pulseAnimation.value,
                                child: child,
                              );
                            },
                            child: Container(
                              height: 190,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    primaryColor.withAlpha(15),
                                    const Color(0xFF06B6D4).withAlpha(10),
                                    const Color(0xFF1A2940),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryColor.withAlpha(40),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                                    ).createShader(bounds),
                                    child: const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 52,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Pilih atau Ambil Foto Sampah',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isCameraSupported
                                        ? 'Kamera, Galeri, atau Preset Sampel'
                                        : 'Galeri atau Preset Sampel',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Action Buttons: Camera & Gallery
                        Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.camera_alt,
                                label: 'Kamera',
                                gradientColors: const [Color(0xFF059669), Color(0xFF10B981)],
                                isSupported: _isCameraSupported,
                                onPressed: () => _pickImage(ImageSource.camera),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.photo_library,
                                label: 'Galeri',
                                gradientColors: const [Color(0xFF06B6D4), Color(0xFF0EA5E9)],
                                onPressed: () => _pickImage(ImageSource.gallery),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Analyze Button
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: (_selectedImageBytes != null && !_isLoading)
                                ? const LinearGradient(
                                    colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: (_selectedImageBytes != null && !_isLoading)
                                ? [
                                    BoxShadow(
                                      color: primaryColor.withAlpha(60),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: ElevatedButton.icon(
                            onPressed: (_selectedImageBytes != null && !_isLoading)
                                ? _classifyImage
                                : null,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome, size: 20),
                            label: Text(
                              _isLoading ? 'Menganalisis...' : 'Klasifikasikan Sampah',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (_selectedImageBytes != null && !_isLoading)
                                  ? Colors.transparent
                                  : const Color(0xFF1E3348),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFF1E3348),
                              disabledForegroundColor: const Color(0xFF475569),
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                            ),
                          ),
                        ),

                        // Error Message Box
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444).withAlpha(15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFEF4444).withAlpha(40)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Color(0xFFFCA5A5), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick 1-Click Test Samples
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                              ).createShader(bounds),
                              child: const Icon(Icons.touch_app, size: 22, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Uji Coba Cepat',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih sampel untuk menguji klasifikasi tanpa kamera:',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _sampleChip('Plastik', const Color(0xFFF59E0B), '🧴'),
                            _sampleChip('Organik', const Color(0xFF10B981), '🌿'),
                            _sampleChip('Kertas', const Color(0xFF3B82F6), '📄'),
                            _sampleChip('Kardus', const Color(0xFFD97706), '📦'),
                            _sampleChip('Logam', const Color(0xFF64748B), '🥫'),
                            _sampleChip('Kaca', const Color(0xFF06B6D4), '🍾'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Navigation Cards (Guide & History)
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          onTap: widget.onNavigateToGuide,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF059669).withAlpha(20),
                              const Color(0xFF1A2940).withAlpha(200),
                            ],
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('📚', style: TextStyle(fontSize: 28)),
                              SizedBox(height: 10),
                              Text(
                                'Panduan 6 Kategori',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Edukasi tempat sampah & 3R',
                                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          onTap: widget.onNavigateToHistory,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF06B6D4).withAlpha(20),
                              const Color(0xFF1A2940).withAlpha(200),
                            ],
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('🕒', style: TextStyle(fontSize: 28)),
                              SizedBox(height: 10),
                              Text(
                                'Riwayat Pemilahan',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Data tersimpan di SQLite',
                                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sampleChip(String name, Color color, String emoji) {
    return ActionChip(
      avatar: Text(emoji, style: const TextStyle(fontSize: 14)),
      label: Text(
        name,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
      backgroundColor: color.withAlpha(20),
      side: BorderSide(color: color.withAlpha(60)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onPressed: () => _generateSampleImage(name, color),
    );
  }
}

/// Custom styled action button with gradient
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> gradientColors;
  final VoidCallback onPressed;
  final bool isSupported;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.gradientColors,
    required this.onPressed,
    this.isSupported = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSupported
              ? gradientColors.map((c) => c.withAlpha(25)).toList()
              : [const Color(0xFF1E3348), const Color(0xFF1E3348)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSupported
              ? gradientColors.first.withAlpha(60)
              : Colors.white.withAlpha(12),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSupported ? gradientColors.first : const Color(0xFF475569),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSupported ? gradientColors.first : const Color(0xFF475569),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (!isSupported) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.desktop_windows,
                    size: 12,
                    color: Colors.white.withAlpha(40),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
