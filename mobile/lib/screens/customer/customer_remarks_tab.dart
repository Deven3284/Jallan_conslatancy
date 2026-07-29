import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/my_profile.dart';
import '../../services/auth_service.dart';
import '../../services/my_profile_service.dart';
import '../../theme/app_theme.dart';

class CustomerRemarksTab extends StatefulWidget {
  final MyProfile profile;
  final VoidCallback onRefresh;

  const CustomerRemarksTab({
    super.key,
    required this.profile,
    required this.onRefresh,
  });

  @override
  State<CustomerRemarksTab> createState() => _CustomerRemarksTabState();
}

class _CustomerRemarksTabState extends State<CustomerRemarksTab> {
  final _controller = TextEditingController();
  final _service = MyProfileService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.profile.customerRemarks ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final token = context.read<AuthService>().accessToken!;
    try {
      await _service.updateMyRemarks(
          token: token, remarks: _controller.text.trim());
      widget.onRefresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Remarks saved successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // ── Your Remarks Input ──────────────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Important Remarks from Customer',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(
                  'Share any update, information or remarks about your application.',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5)),
              const SizedBox(height: 20),
              Text('Your Remarks',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 5,
                  maxLength: 500,
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(14),
                    counterText: '',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text('${_controller.text.length}/500',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.textSecondary)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text('Save Remarks',
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // ── Admin Remarks (read-only) ──────────────────
        Text('Admin Remarks',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: (widget.profile.adminRemarks != null &&
                  widget.profile.adminRemarks!.isNotEmpty)
              ? Text(
                  widget.profile.adminRemarks!,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.6),
                )
              : Text(
                  'No remarks from admin yet.',
                  style: GoogleFonts.poppins(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
        ),
      ],
    );
  }
}
