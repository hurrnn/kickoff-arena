import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class LoginIdentifierField extends StatelessWidget {
  const LoginIdentifierField({
    super.key,
    required this.controller,
    required this.validator,
  });

  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email atau No. WhatsApp',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username],
          validator: validator,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: const InputDecoration(
            hintText: 'kapten@futsal.id atau 08123xxx',
            prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
          ),
        ),
      ],
    );
  }
}
