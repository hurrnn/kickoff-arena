import 'package:drift/drift.dart' show DriftWrappedException;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/session/user_session.dart';
import '../../../../core/database/database.dart';
import '../../register/presentation/register_page.dart';
import 'widgets/login_actions.dart';
import 'widgets/login_footer.dart';
import 'widgets/login_header.dart';
import 'widgets/login_identifier_field.dart';
import 'widgets/login_password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _rememberAccount = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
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
                  const LoginHeader(),
                  const SizedBox(height: 24),
                  _loginCard(),
                  const SizedBox(height: 24),
                  LoginFooter(
                    onRegister: _openRegistration,
                    onHelp: () =>
                        _showMessage('Bantuan admin lapangan belum tersedia.'),
                    onRules: () =>
                        _showMessage('Aturan sparring belum tersedia.'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceHighest),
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
              LoginIdentifierField(
                controller: _identifierController,
                validator: _validateIdentifier,
              ),
              const SizedBox(height: 14),
              LoginPasswordField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                onVisibilityChanged: (visible) {
                  setState(() => _isPasswordVisible = visible);
                },
                validator: _validatePassword,
                onForgotPassword: () =>
                    _showMessage('Pemulihan kata sandi belum tersedia.'),
              ),
              const SizedBox(height: 14),
              LoginActions(
                isLoading: _isSubmitting,
                rememberAccount: _rememberAccount,
                onRememberAccountChanged: (value) {
                  setState(() => _rememberAccount = value);
                },
                onLogin: _submit,
                onGoogleLogin: () =>
                    _showMessage('Masuk dengan Google belum diintegrasikan.'),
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
        const Icon(
          Icons.sports_score_outlined,
          size: 22,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          'Masuk ke Akun',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  String? _validateIdentifier(String? value) {
    final identifier = value?.trim() ?? '';
    if (identifier.isEmpty) {
      return 'Email atau nomor WhatsApp wajib diisi.';
    }

    if (identifier.contains('@')) {
      final isEmail = RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      ).hasMatch(identifier);
      return isEmail ? null : 'Masukkan alamat email yang valid.';
    }

    final phone = identifier.replaceAll(RegExp(r'[\s()-]'), '');
    final isPhone = RegExp(r'^\+?[0-9]{8,15}$').hasMatch(phone);
    return isPhone ? null : 'Masukkan email atau nomor WhatsApp yang valid.';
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final user = await widget.database.loginUser(
        identifier: _identifierController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      if (user == null) {
        _showMessage('Email/nomor WhatsApp atau kata sandi salah.');
        return;
      }

      await UserSessionScope.of(context).signIn(user);
    } on DriftWrappedException {
      if (!mounted) {
        return;
      }
      _showMessage('Database akun tidak dapat dibuka. Coba lagi.');
    } on SessionPersistenceException {
      if (!mounted) {
        return;
      }
      _showMessage('Sesi login gagal disimpan. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _openRegistration() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterPage(database: widget.database),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
