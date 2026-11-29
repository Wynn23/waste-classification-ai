import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthSuccess;

  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (_isLogin) {
      final res = await ApiService.login(username, password);
      if (mounted) {
        setState(() => _isLoading = false);
        if (res['success'] == true) {
          widget.onAuthSuccess();
          Navigator.pop(context);
        } else {
          setState(() => _errorMessage = res['message']?.toString() ?? 'Login gagal');
        }
      }
    } else {
      final email = _emailController.text.trim();
      final fullName = _fullNameController.text.trim();

      final res = await ApiService.register(
        username: username,
        email: email,
        password: password,
        fullName: fullName.isNotEmpty ? fullName : null,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        if (res['success'] == true) {
          widget.onAuthSuccess();
          Navigator.pop(context);
        } else {
          setState(() => _errorMessage = res['message']?.toString() ?? 'Registrasi gagal');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 22),
                    tooltip: 'Kembali',
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    color: AppColors.ink,
                    child: const Icon(Icons.recycling, color: AppColors.signal, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Text('WASTEAI', style: appText(size: 14, weight: FontWeight.w800, letterSpacing: -0.2)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isLogin ? 'Masuk ke akun Anda' : 'Buat akun baru',
                        style: appText(size: 26, weight: FontWeight.w800, height: 1.02, letterSpacing: -0.8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin
                            ? 'Riwayat dan poin tersimpan permanen setelah masuk.'
                            : 'Simpan riwayat klasifikasi dan poin di semua perangkat.',
                        style: appText(size: 12, color: AppColors.inkSoft, height: 1.5),
                      ),
                      const SizedBox(height: 20),

                      if (_errorMessage != null) ...[
                        Container(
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
                                  style: appText(size: 12, weight: FontWeight.w600, color: AppColors.brick, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      TextFormField(
                        controller: _usernameController,
                        style: appText(size: 13),
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person_outline, size: 20),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Username wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _fullNameController,
                          style: appText(size: 13),
                          decoration: const InputDecoration(
                            labelText: 'Nama lengkap, opsional',
                            prefixIcon: Icon(Icons.badge_outlined, size: 20),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: appText(size: 13),
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined, size: 20),
                          ),
                          validator: (val) {
                            if (val == null || !val.contains('@')) {
                              return 'Masukkan email yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: appText(size: 13),
                        decoration: InputDecoration(
                          labelText: 'Kata sandi',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 20,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      AppPrimaryButton(
                        label: _isLogin ? 'Masuk' : 'Buat akun',
                        icon: _isLogin ? Icons.login : Icons.person_add_alt,
                        loading: _isLoading,
                        onPressed: _isLoading ? null : _submit,
                      ),
                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isLogin = !_isLogin;
                            _errorMessage = null;
                          });
                        },
                        child: Text(
                          _isLogin ? 'Belum punya akun? Daftar' : 'Sudah punya akun? Masuk',
                          style: appText(size: 12, weight: FontWeight.w800),
                        ),
                      ),

                      if (_isLogin) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.signal.withAlpha(45),
                            border: Border.all(color: AppColors.ink, width: 1.5),
                          ),
                          child: Text(
                            'Akun uji coba: ecouser / admin123',
                            textAlign: TextAlign.center,
                            style: appText(size: 11, weight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
