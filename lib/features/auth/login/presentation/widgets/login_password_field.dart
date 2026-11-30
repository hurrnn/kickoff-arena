import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class LoginPasswordField extends StatelessWidget {
  const LoginPasswordField({
    super.key,
    required this.controller,
    required this.obscureText,
    required this.onVisibilityChanged,
    required this.validator,
    required this.onForgotPassword,
  });

  final TextEditingController controller;
  final bool obscureText;
  final ValueChanged<bool> onVisibilityChanged;
  final String? Function(String?) validator;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Kata Sandi (Password)',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: onForgotPassword,
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Lupa Password?'),
            ),
          ],
        ),
        const SizedBox(height: 2),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          validator: validator,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Minimal 6 karakter',
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              tooltip: obscureText
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              onPressed: () => onVisibilityChanged(!obscureText),
              icon: Icon(
                obscureText ? Icons.visibility_outlined : Icons.visibility_off,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
