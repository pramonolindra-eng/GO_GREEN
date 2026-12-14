import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/content_width.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  bool _obscure = true;
  bool _isLoading = false;
  String? _emailError;
  String? _passError;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Validasi visual sederhana (hanya cek kosong).
    // TODO(logic): ganti dengan validasi format email + autentikasi sungguhan.
    final emailEmpty = _email.text.trim().isEmpty;
    final passEmpty = _pass.text.isEmpty;
    setState(() {
      _emailError = emailEmpty ? 'Email wajib diisi' : null;
      _passError = passEmpty ? 'Password wajib diisi' : null;
    });
    if (emailEmpty || passEmpty) return;

    setState(() => _isLoading = true);
    // TODO(logic): panggil API login; delay ini hanya simulasi state loading.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ContentWidth(
            maxWidth: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.lg),
                Container(
                  height: 174,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2E8755), Color(0xFF174A35)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Stack(
                    children: [
                      Positioned(right: -30, top: -55, child: Container(width: 170, height: 170, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), shape: BoxShape.circle))),
                      Positioned(right: 25, bottom: -38, child: Icon(Icons.eco_rounded, size: 150, color: Colors.white.withValues(alpha: .10))),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Container(width: 43, height: 43, decoration: BoxDecoration(color: const Color(0xFFD5F05B), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.spa_rounded, color: Color(0xFF174A35), size: 25)),
                          const SizedBox(height: 14),
                          Text('GO GREEN', style: AppText.h1.copyWith(color: Colors.white, letterSpacing: 2.2, fontSize: 23)),
                          const SizedBox(height: 3),
                          Text('Small actions, greener future.', style: AppText.caption.copyWith(color: Colors.white.withValues(alpha: .82))),
                        ]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Selamat Datang!', textAlign: TextAlign.left, style: AppText.h1.copyWith(fontSize: 25)),
                const SizedBox(height: AppSpacing.xs),
                Text('Masuk dan lanjutkan langkah kecilmu untuk bumi.', textAlign: TextAlign.left, style: AppText.body.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  label: 'Email',
                  hint: 'email@example.com',
                  controller: _email,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  errorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) {
                      setState(() => _emailError = null);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password',
                  hint: 'Masukkan password',
                  controller: _pass,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  textInputAction: TextInputAction.done,
                  errorText: _passError,
                  onChanged: (_) {
                    if (_passError != null) {
                      setState(() => _passError = null);
                    }
                  },
                  onSubmitted: (_) {
                    if (!_isLoading) _submit();
                  },
                  suffix: IconButton(
                    tooltip: _obscure
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    // TODO(logic): alur lupa password.
                    onPressed: () {},
                    child: const Text('Lupa Password?'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: AppButton(
                    label: 'Masuk',
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Text('atau', style: AppText.caption),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun?',
                      style: AppText.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      // TODO(logic): halaman pendaftaran.
                      onPressed: () {},
                      child: const Text('Daftar'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
