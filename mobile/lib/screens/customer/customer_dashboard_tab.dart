import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/my_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/premium_card.dart';
import 'write_review_screen.dart';

class CustomerDashboardTab extends StatelessWidget {
  final MyProfile profile;
  final VoidCallback onRefresh;
  final VoidCallback onGoToRemarks;
  final VoidCallback onGoToProfile;
  final VoidCallback onGoToDocuments;

  const CustomerDashboardTab({
    super.key,
    required this.profile,
    required this.onRefresh,
    required this.onGoToRemarks,
    required this.onGoToProfile,
    required this.onGoToDocuments,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning! ☀️';
    if (hour >= 12 && hour < 17) return 'Good Afternoon! 🌤️';
    if (hour >= 17 && hour < 21) return 'Good Evening! 🌆';
    return 'Good Night! 🌙';
  }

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
    final pendingCount = profile.pendingDocuments
        .where((d) => d.status.toLowerCase() == 'pending')
        .length;

    return Container(
      color: Colors.white,
      child: RefreshIndicator(
        onRefresh: () async => onRefresh(),
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
          // ── Greeting Card ─────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black,
                  Colors.grey.shade800,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_getGreeting(),
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 4),
                Text(
                  profile.firmName?.isNotEmpty == true
                      ? profile.firmName!
                      : profile.fullName,
                  style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Current Status ─────────────────────────────
          PremiumCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.info_outline_rounded,
                      color: Colors.orange, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current Status',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        profile.currentStatus,
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.orange),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Loan Amount & Bank ─────────────────────────
          Row(
            children: [
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.currency_rupee_rounded,
                          color: Colors.blue, size: 22),
                      const SizedBox(height: 10),
                      Text('Loan Amount',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        _fmtAmount(profile.loanAmount),
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.account_balance_rounded,
                          color: Colors.indigo, size: 22),
                      const SizedBox(height: 10),
                      Text('Bank',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        profile.bankName?.isNotEmpty == true
                            ? profile.bankName!
                            : 'N/A',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Executive & HOD ────────────────────────────
          PremiumCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildTeamRow(
                    icon: Icons.badge_rounded,
                    iconColor: Colors.teal,
                    label: 'Case Handling Executive',
                    value: profile.caseHandlingExecutive),
                const Divider(height: 1, color: AppColors.border),
                _buildTeamRow(
                    icon: Icons.supervisor_account_rounded,
                    iconColor: Colors.purple,
                    label: 'HOD (Head of Department)',
                    value: profile.hod),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Action List ────────────────────────────────
          PremiumCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildActionRow(
                  icon: Icons.description_outlined,
                  iconColor: Colors.orange,
                  title: 'Pending Documents',
                  trailing: pendingCount > 0
                      ? _badge('$pendingCount Pending', Colors.red)
                      : Text('None',
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: AppColors.textSecondary)),
                  onTap: onGoToDocuments,
                ),
                const Divider(height: 1, color: AppColors.border),
                // ── Only Customer Deadline (set by admin) ──
                _buildInfoRow(
                    icon: Icons.calendar_today_rounded,
                    iconColor: Colors.green,
                    title: 'Deadline',
                    value: _fmtDate(profile.customerDeadline)),
                const Divider(height: 1, color: AppColors.border),
                _buildActionRow(
                  icon: Icons.chat_bubble_outline,
                  iconColor: Colors.red,
                  title: 'Remarks (From Admin)',
                  trailing: _badge('View Details', Colors.red),
                  onTap: onGoToRemarks,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // ── Rate Our Service Button ──────────────────────
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WriteReviewScreen()),
                );
              },
              icon: const Icon(Icons.star_rate_rounded, color: Colors.amber),
              label: Text(
                'Rate Our Service',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      );

  Widget _buildTeamRow(
      {required IconData icon,
      required Color iconColor,
      required String label,
      String? value}) {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  value?.isNotEmpty == true ? value! : 'Not Assigned',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      {required IconData icon,
      required Color iconColor,
      required String title,
      required String value}) {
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
              child: Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary))),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildActionRow(
      {required IconData icon,
      required Color iconColor,
      required String title,
      required Widget trailing,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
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
                child: Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary))),
            trailing,
          ],
        ),
      ),
    );
  }
}
