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

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNext = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;

  String? _currentError;
  String? _nextError;
  String? _confirmError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final curErr = Validators.password(_current.text);
    final nextErr = Validators.password(_next.text);
    final confErr = Validators.confirmPassword(_confirm.text, _next.text);

    setState(() {
      _currentError = curErr;
      _nextError = nextErr;
      _confirmError = confErr;
    });

    if (curErr != null || nextErr != null || confErr != null) return;

    setState(() => _isSaving = true);
    try {
      await context.read<AppStore>().changePassword(
            currentPassword: _current.text,
            password: _next.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      AppSnackBar.success(context, 'Password berhasil diperbarui.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _currentError =
            e.firstFieldError('current_password') ?? _currentError;
        _nextError = e.firstFieldError('password') ?? _nextError;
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ContentWidth(
            maxWidth: 480,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Password Saat Ini',
                  hint: 'Masukkan password saat ini',
                  controller: _current,
                  enabled: !_isSaving,
                  obscure: _obscureCurrent,
                  prefixIcon: Icons.lock_outline_rounded,
                  textInputAction: TextInputAction.next,
                  errorText: _currentError,
                  onChanged: (value) {
                    if (_currentError == null) return;
                    setState(() => _currentError = Validators.password(value));
                  },
                  suffix: IconButton(
                    tooltip: _obscureCurrent
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password Baru',
                  hint: 'Minimal 6 karakter',
                  controller: _next,
                  enabled: !_isSaving,
                  obscure: _obscureNext,
                  prefixIcon: Icons.lock_reset_rounded,
                  textInputAction: TextInputAction.next,
                  errorText: _nextError,
                  onChanged: (value) {
                    if (_nextError == null) return;
                    setState(() => _nextError = Validators.password(value));
                  },
                  suffix: IconButton(
                    tooltip: _obscureNext
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () =>
                        setState(() => _obscureNext = !_obscureNext),
                    icon: Icon(
                      _obscureNext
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
                  enabled: !_isSaving,
                  obscure: _obscureConfirm,
                  prefixIcon: Icons.check_circle_outline_rounded,
                  textInputAction: TextInputAction.done,
                  errorText: _confirmError,
                  onChanged: (value) {
                    if (_confirmError == null) return;
                    setState(
                      () => _confirmError = Validators.confirmPassword(
                        value,
                        _next.text,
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
                AppButton(
                  label: 'Perbarui Password',
                  isLoading: _isSaving,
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
