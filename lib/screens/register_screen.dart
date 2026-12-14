import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api/api.dart';
import '../state/state.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/app_button.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_text_field.dart';
import '../widgets/content_width.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passError;
  String? _confirmError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final nameErr = Validators.name(_name.text);
    final emailErr = Validators.email(_email.text);
    final passErr = Validators.password(_pass.text);
    final confirmErr = Validators.confirmPassword(_confirm.text, _pass.text);

    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
      _passError = passErr;
      _confirmError = confirmErr;
    });

    if (nameErr != null ||
        emailErr != null ||
        passErr != null ||
        confirmErr != null) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      await context.read<AppStore>().register(
            name: _name.text,
            email: _email.text,
            password: _pass.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      AppSnackBar.success(context, 'Akun berhasil dibuat!');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _nameError = e.firstFieldError('name') ?? _nameError;
        _emailError = e.firstFieldError('email') ?? _emailError;
        _passError = e.firstFieldError('password') ?? _passError;
        _confirmError =
            e.firstFieldError('password_confirmation') ?? _confirmError;
      });
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Pendaftaran gagal. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.fixed,
          backgroundColor: AppColors.dangerDark,
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ContentWidth(
            maxWidth: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Buat Akun Baru', style: AppText.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Mulai catat aksi ramah lingkunganmu dan kumpulkan poin.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Nama Lengkap',
                  hint: 'Nama kamu',
                  controller: _name,
                  enabled: !_isLoading,
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  errorText: _nameError,
                  onChanged: (value) {
                    if (_nameError == null) return;
                    setState(() => _nameError = Validators.name(value));
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Email',
                  hint: 'email@example.com',
                  controller: _email,
                  enabled: !_isLoading,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  errorText: _emailError,
                  onChanged: (value) {
                    if (_emailError == null) return;
                    setState(() => _emailError = Validators.email(value));
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password',
                  hint: 'Minimal 6 karakter',
                  controller: _pass,
                  enabled: !_isLoading,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: _obscurePass,
                  textInputAction: TextInputAction.next,
                  errorText: _passError,
                  onChanged: (value) {
                    if (_passError == null) return;
                    setState(() => _passError = Validators.password(value));
                  },
                  suffix: IconButton(
                    tooltip: _obscurePass
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                    icon: Icon(
                      _obscurePass
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password',
                  controller: _confirm,
                  enabled: !_isLoading,
                  prefixIcon: Icons.lock_reset_rounded,
                  obscure: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  errorText: _confirmError,
                  onChanged: (value) {
                    if (_confirmError == null) return;
                    setState(
                      () => _confirmError = Validators.confirmPassword(
                        value,
                        _pass.text,
                      ),
                    );
                  },
                  onSubmitted: (_) => _submit(),
                  suffix: IconButton(
                    tooltip: _obscureConfirm
                        ? 'Tampilkan konfirmasi password'
                        : 'Sembunyikan konfirmasi password',
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: AppButton(
                    label: 'Daftar',
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sudah punya akun?',
                      style: AppText.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed:
                          _isLoading ? null : () => Navigator.pop(context),
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
