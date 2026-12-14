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

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final _email = TextEditingController(text: widget.initialEmail ?? '');
  final _token = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  String? _emailError;
  String? _tokenError;
  String? _passError;
  String? _confirmError;

  @override
  void dispose() {
    _email.dispose();
    _token.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final emailErr = Validators.email(_email.text);
    final tokenErr =
        _token.text.trim().isEmpty ? 'Kode/token reset wajib diisi.' : null;
    final passErr = Validators.password(_pass.text);
    final confirmErr = Validators.confirmPassword(_confirm.text, _pass.text);

    setState(() {
      _emailError = emailErr;
      _tokenError = tokenErr;
      _passError = passErr;
      _confirmError = confirmErr;
    });

    if (emailErr != null ||
        tokenErr != null ||
        passErr != null ||
        confirmErr != null) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final msg = await context.read<AppStore>().resetPassword(
            email: _email.text,
            token: _token.text,
            password: _pass.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      AppSnackBar.success(context, msg);
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _emailError = e.firstFieldError('email') ?? _emailError;
        _tokenError = e.firstFieldError('token') ?? _tokenError;
        _passError = e.firstFieldError('password') ?? _passError;
        _confirmError =
            e.firstFieldError('password_confirmation') ?? _confirmError;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.fixed,
            backgroundColor: AppColors.dangerDark,
            content: Text(e.message),
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atur Password Baru')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ContentWidth(
            maxWidth: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Masukkan Token Reset', style: AppText.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Gunakan kode/token yang dikirim ke emailmu untuk mengganti password.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),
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
                  label: 'Token Reset',
                  hint: 'Masukkan token reset',
                  controller: _token,
                  enabled: !_isLoading,
                  prefixIcon: Icons.vpn_key_outlined,
                  textInputAction: TextInputAction.next,
                  errorText: _tokenError,
                  onChanged: (value) {
                    if (_tokenError == null) return;
                    setState(
                      () => _tokenError =
                          value.trim().isEmpty ? 'Kode/token reset wajib diisi.' : null,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password Baru',
                  hint: 'Minimal 6 karakter',
                  controller: _pass,
                  enabled: !_isLoading,
                  obscure: _obscurePass,
                  prefixIcon: Icons.lock_outline_rounded,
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
                  label: 'Konfirmasi Password Baru',
                  hint: 'Ulangi password baru',
                  controller: _confirm,
                  enabled: !_isLoading,
                  obscure: _obscureConfirm,
                  prefixIcon: Icons.check_circle_outline_rounded,
                  textInputAction: TextInputAction.done,
                  errorText: _confirmError,
                  onChanged: (value) {
                    if (_confirmError == null) return;
                    setState(
                      () => _confirmError =
                          Validators.confirmPassword(value, _pass.text),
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
                AppButton(
                  label: 'Simpan Password Baru',
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
