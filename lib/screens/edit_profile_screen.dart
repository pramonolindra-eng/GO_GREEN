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

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;

  bool _isSaving = false;
  String? _nameError;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppStore>().user;
    _name = TextEditingController(text: user.name);
    _email = TextEditingController(text: user.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final nameErr = Validators.name(_name.text);
    final emailErr = Validators.email(_email.text);
    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
    });
    if (nameErr != null || emailErr != null) return;

    setState(() => _isSaving = true);
    try {
      await context.read<AppStore>().updateProfile(
            name: _name.text,
            email: _email.text,
          );
      if (!mounted) return;
      AppSnackBar.success(context, 'Profil berhasil diperbarui.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _nameError = e.firstFieldError('name') ?? _nameError;
        _emailError = e.firstFieldError('email') ?? _emailError;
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
      appBar: AppBar(title: const Text('Edit Profil')),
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
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  controller: _name,
                  enabled: !_isSaving,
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
                  enabled: !_isSaving,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  errorText: _emailError,
                  onChanged: (value) {
                    if (_emailError == null) return;
                    setState(() => _emailError = Validators.email(value));
                  },
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Simpan Perubahan',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
