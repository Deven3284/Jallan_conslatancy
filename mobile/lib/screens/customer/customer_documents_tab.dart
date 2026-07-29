import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/my_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/premium_card.dart';

class CustomerDocumentsTab extends StatelessWidget {
  final MyProfile profile;

  const CustomerDocumentsTab({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final pendingDocs = profile.pendingDocuments
        .where((d) => d.status.toLowerCase() == 'pending')
        .toList();
    final receivedDocs = profile.pendingDocuments
        .where((d) => d.status.toLowerCase() != 'pending')
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Pending Documents',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        if (pendingDocs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text('No pending documents. 🎉',
                    style: GoogleFonts.poppins(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            ),
          ),
        ...pendingDocs.map((doc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PremiumCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.description,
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
        if (receivedDocs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Received Documents',
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ...receivedDocs.map((doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PremiumCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.check_circle,
                            color: Colors.green, size: 20),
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
                            color: Colors.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('Received',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green)),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }
}
