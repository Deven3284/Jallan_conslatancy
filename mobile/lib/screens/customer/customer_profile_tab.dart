import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/my_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/premium_card.dart';

class CustomerProfileTab extends StatelessWidget {
  final MyProfile profile;

  const CustomerProfileTab({super.key, required this.profile});

  String _fmtDate(DateTime? d) =>
      d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

  String _fmtAmount(String? amount) {
    if (amount == null || amount.isEmpty) return 'N/A';
    try {
      final num value = num.parse(amount);
      final formatter = NumberFormat('#,##,##,###', 'en_IN');
      return '₹ ${formatter.format(value)}';
    } catch (_) {
      return '₹ $amount';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingDocs = profile.pendingDocuments
        .where((d) => d.status.toLowerCase() == 'pending')
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // ── Personal Information ──────────────────────
        _sectionTitle('Personal Information'),
        const SizedBox(height: 10),
        PremiumCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _iconRow(
                icon: Icons.person_outline_rounded,
                iconColor: Colors.blue,
                title: 'Full Name',
                value: profile.fullName,
              ),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.phone_outlined,
                iconColor: Colors.green,
                title: 'Mobile Number',
                value: profile.phoneNumber,
              ),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.cake_outlined,
                iconColor: Colors.purple,
                title: 'Date of Birth',
                value: _fmtDate(profile.dateOfBirth),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── Loan Details ──────────────────────────────
        _sectionTitle('Loan Details'),
        const SizedBox(height: 10),
        PremiumCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _iconRow(
                icon: Icons.business_outlined,
                iconColor: Colors.orange,
                title: 'Firm Name',
                value: profile.firmName?.isNotEmpty == true
                    ? profile.firmName!
                    : 'Not set',
              ),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.currency_rupee_rounded,
                iconColor: Colors.teal,
                title: 'Loan Amount',
                value: _fmtAmount(profile.loanAmount),
              ),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.account_balance_outlined,
                iconColor: Colors.indigo,
                title: 'Bank Name',
                value: profile.bankName?.isNotEmpty == true
                    ? profile.bankName!
                    : 'Not set',
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── Team Assignment ───────────────────────────
        _sectionTitle('Team Assignment'),
        const SizedBox(height: 10),
        PremiumCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _iconRow(
                icon: Icons.person_pin_outlined,
                iconColor: Colors.brown,
                title: 'Case Handling Executive',
                value: profile.caseHandlingExecutive?.isNotEmpty == true
                    ? profile.caseHandlingExecutive!
                    : 'Not Assigned',
              ),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.supervisor_account_outlined,
                iconColor: Colors.deepPurple,
                title: 'HOD',
                value: profile.hod?.isNotEmpty == true
                    ? profile.hod!
                    : 'Not Assigned',
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── Status & Deadline ─────────────────────────
        _sectionTitle('Application Status'),
        const SizedBox(height: 10),
        PremiumCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _statusRow(),
              const Divider(height: 1, color: AppColors.border),
              _iconRow(
                icon: Icons.calendar_today_rounded,
                iconColor: Colors.green,
                title: 'Deadline',
                value: _fmtDate(profile.customerDeadline),
              ),
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.10),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.description_rounded,
                          color: Colors.red, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text('Pending Documents',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary))),
                    pendingDocs.isNotEmpty
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text('${pendingDocs.length} Pending',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red)),
                          )
                        : Text('None',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Admin Remarks ─────────────────────────────
        if (profile.adminRemarks != null &&
            profile.adminRemarks!.isNotEmpty) ...[
          const SizedBox(height: 20),
          _sectionTitle('Important Remarks (From Admin)'),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Colors.orange, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(profile.adminRemarks!,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.5)),
                ),
              ],
            ),
          ),
        ],

        // ── Pending Documents List ────────────────────
        if (pendingDocs.isNotEmpty) ...[
          const SizedBox(height: 20),
          _sectionTitle('Pending Documents'),
          const SizedBox(height: 10),
          ...pendingDocs.map((doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.description_rounded,
                            color: Colors.orange, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(doc.documentName,
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('Pending',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange)),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 0.2),
      );

  Widget _iconRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.right,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _statusRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.10),
                shape: BoxShape.circle),
            child: const Icon(Icons.info_outline_rounded,
                color: Colors.orange, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text('Current Status',
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Text(profile.currentStatus,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange)),
          ),
        ],
      ),
    );
  }
}
