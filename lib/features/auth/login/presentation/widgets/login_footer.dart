import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/theme/app_theme.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({
    super.key,
    required this.onRegister,
    required this.onHelp,
    required this.onRules,
  });

  final VoidCallback onRegister;
  final VoidCallback onHelp;
  final VoidCallback onRules;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Belum punya akun?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            TextButton(
              onPressed: onRegister,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Text(
                'Daftar Tim Baru',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            _FooterAction(
              icon: Icons.support_agent,
              label: 'Bantuan Admin Lapangan',
              onPressed: onHelp,
            ),
            const Text('•', style: TextStyle(color: AppColors.surfaceHighest)),
            _FooterAction(
              icon: Icons.verified_outlined,
              label: 'Aturan Sparring',
              onPressed: onRules,
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.outline,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 14),
      label: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
    );
  }
}
