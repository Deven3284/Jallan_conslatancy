import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/my_profile.dart';
import '../../theme/app_theme.dart';

class CustomerTimelineTab extends StatelessWidget {
  final MyProfile profile;

  const CustomerTimelineTab({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Timeline', style: GoogleFonts.poppins(color: AppColors.textPrimary)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Text('Timeline coming soon...', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
      ),
    );
  }
}
