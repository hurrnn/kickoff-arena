import 'package:flutter/material.dart';
import 'package:drift/drift.dart'
    show DriftWrappedException, InvalidDataException;

import '../../../../core/theme/app_theme.dart';
import '../../../../core/session/user_session.dart';
import '../../../../core/database/database.dart';
import 'widgets/password_field.dart';
import 'widgets/registration_actions.dart';
import 'widgets/registration_footer.dart';
import 'widgets/registration_header.dart';
import 'widgets/registration_terms.dart';
import 'widgets/registration_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _captainNameController = TextEditingController();
  final _teamNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _hasAcceptedTerms = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _captainNameController.dispose();
    _teamNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const RegistrationHeader(),
                  const SizedBox(height: 24),
                  _registrationCard(context),
                  const SizedBox(height: 24),
                  RegistrationFooter(
                    onLogin: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _registrationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceHighest, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(context),
              const SizedBox(height: 18),
              RegistrationTextField(
                label: 'Nama Lengkap Kapten',
                hintText: 'mis. Reza Pratama',
                icon: Icons.person_outline,
                controller: _captainNameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                isRequired: true,
                validator: _validateCaptainName,
              ),
              const SizedBox(height: 14),
              RegistrationTextField(
                label: 'Nama Tim Futsal',
                hintText: 'mis. Garuda Muda FC',
                icon: Icons.shield_outlined,
                controller: _teamNameController,
                textInputAction: TextInputAction.next,
                validator: _requiredField('Nama tim wajib diisi.'),
              ),
              const SizedBox(height: 14),
              RegistrationTextField(
                label: 'Nomor WhatsApp / HP',
                hintText: '081234567890',
                icon: Icons.phone_android,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: _validatePhone,
              ),
              const SizedBox(height: 14),
              RegistrationTextField(
                label: 'Email Tim',
                hintText: 'kapten@garudafc.com',
                icon: Icons.mail_outline,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: _validateEmail,
              ),
              const SizedBox(height: 14),
              PasswordField(
                label: 'Kata Sandi (Password)',
                hintText: 'Minimal 6 karakter',
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onVisibilityChanged: (visible) {
                  setState(() => _isPasswordVisible = visible);
                },
                validator: _validatePassword,
              ),
              const SizedBox(height: 14),
              PasswordField(
                label: 'Konfirmasi Kata Sandi',
                hintText: 'Ulangi kata sandi',
                controller: _confirmPasswordController,
                obscureText: !_isConfirmPasswordVisible,
                textInputAction: TextInputAction.done,
                onVisibilityChanged: (visible) {
                  setState(() => _isConfirmPasswordVisible = visible);
                },
                validator: _validatePasswordConfirmation,
              ),
              const SizedBox(height: 12),
              RegistrationTerms(
                value: _hasAcceptedTerms,
                onChanged: (value) => setState(() => _hasAcceptedTerms = value),
              ),
              const SizedBox(height: 18),
              RegistrationActions(
                isLoading: _isSubmitting,
                onRegister: _submit,
                onGoogleRegister: () =>
                    _showMessage('Pendaftaran Google belum diintegrasikan.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.group_add_outlined,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Informasi Kapten & Skuad',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  String? _validateCaptainName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama kapten wajib diisi.';
    }
    return null;
  }

  FormFieldValidator<String> _requiredField(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi.';
    }
    final isValid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(value.trim());
    return isValid ? null : 'Masukkan alamat email yang valid.';
  }

  String? _validatePhone(String? value) {
    final phone = value?.replaceAll(RegExp(r'[\s()-]'), '') ?? '';
    if (phone.isEmpty) {
      return 'Nomor WhatsApp wajib diisi.';
    }
    return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(phone)
        ? null
        : 'Masukkan nomor WhatsApp yang valid.';
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  String? _validatePasswordConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi.';
    }
    if (value != _passwordController.text) {
      return 'Konfirmasi kata sandi tidak cocok.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_hasAcceptedTerms) {
      _showMessage('Setujui ketentuan untuk melanjutkan.');
      return;
    }

    final session = UserSessionScope.of(context);
    setState(() => _isSubmitting = true);
    try {
      final registered = await widget.database.registerUser(
        captainName: _captainNameController.text,
        teamName: _teamNameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      if (!registered) {
        _showMessage('Email atau nomor WhatsApp sudah terdaftar.');
        return;
      }

      final user = await widget.database.loginUser(
        identifier: _emailController.text,
        password: _passwordController.text,
      );
      if (user == null) {
        _showMessage('Akun dibuat, tetapi sesi login gagal dimulai.');
        return;
      }

      await session.signIn(user);
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Akun berhasil dibuat. Selamat datang!'),
          ),
        );
    } on DriftWrappedException {
      if (!mounted) {
        return;
      }
      _showMessage('Akun gagal disimpan. Periksa data lalu coba lagi.');
    } on InvalidDataException {
      if (!mounted) {
        return;
      }
      _showMessage('Akun gagal disimpan. Periksa data lalu coba lagi.');
    } on SessionPersistenceException {
      if (!mounted) {
        return;
      }
      _showMessage('Sesi login gagal disimpan. Silakan coba masuk kembali.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
