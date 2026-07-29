import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String statusName;
  const StatusBadge({super.key, required this.statusName});

  _StatusStyle get _style {
    switch (statusName.toLowerCase()) {
      case 'application received':
        return const _StatusStyle(
          background: Color(0xFFFFF3E0), // Light Orange
          foreground: Color(0xFFE65100), // Dark Orange
          icon: Icons.inbox_outlined,
        );
      case 'documents pending':
        return const _StatusStyle(
          background: Color(0xFFFFF8E1), // Light Amber
          foreground: Color(0xFFF57F17), // Dark Amber
          icon: Icons.folder_open_outlined,
        );
      case 'loan processing':
        return const _StatusStyle(
          background: Color(0xFFE3F2FD), // Light Blue
          foreground: Color(0xFF1565C0), // Dark Blue
          icon: Icons.autorenew_rounded,
        );
      case 'sanctioned':
        return const _StatusStyle(
          background: Color(0xFFE8F5E9), // Light Green
          foreground: Color(0xFF2E7D32), // Dark Green
          icon: Icons.check_circle_outline_rounded,
        );
      case 'disbursed':
        return const _StatusStyle(
          background: Color(0xFFF3E5F5), // Light Purple
          foreground: Color(0xFF6A1B9A), // Dark Purple
          icon: Icons.account_balance_wallet_outlined,
        );
      case 'rejected':
        return const _StatusStyle(
          background: Color(0xFFFFEBEE), // Light Red
          foreground: Color(0xFFC62828), // Dark Red
          icon: Icons.cancel_outlined,
        );
      default:
        return const _StatusStyle(
          background: Color(0xFFEEEEEE), // Light Grey
          foreground: Color(0xFF616161), // Dark Grey
          icon: Icons.circle_outlined,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _style;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: s.background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        statusName,
        style: GoogleFonts.poppins(
          color: s.foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _StatusStyle {
  final Color background;
  final Color foreground;
  final IconData icon;
  const _StatusStyle({
    required this.background,
    required this.foreground,
    required this.icon,
  });
}