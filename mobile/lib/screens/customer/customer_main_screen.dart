import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/my_profile.dart';
import '../../services/auth_service.dart';
import '../../services/my_profile_service.dart';
import '../login_screen.dart';
import 'customer_dashboard_tab.dart';
import 'customer_remarks_tab.dart';
import 'customer_documents_tab.dart';
import 'customer_profile_tab.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;
  final _service = MyProfileService();
  MyProfile? _profile;
  bool _isLoading = true;
  String? _error;

  static const _tabLabels = ['Dashboard', 'Remarks', 'Documents', 'Profile'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final token = context.read<AuthService>().accessToken;
    if (token == null) return;
    try {
      final profile = await _service.fetchMyProfile(token: token);
      if (mounted) setState(() { _profile = profile; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _onTabTapped(int index) => setState(() => _currentIndex = index);
  void _navigateToRemarks() => setState(() => _currentIndex = 1);
  void _navigateToProfile() => setState(() => _currentIndex = 3);

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to logout?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthService>().logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _profile == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Failed to load profile', style: GoogleFonts.poppins(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadProfile, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final hasPendingDocs = _profile!.pendingDocuments.any((d) => d.status.toLowerCase() == 'pending');
    final hasAdminRemarks = _profile!.adminRemarks != null && _profile!.adminRemarks!.isNotEmpty;

    final tabs = [
      CustomerDashboardTab(
        profile: _profile!,
        onRefresh: _loadProfile,
        onGoToRemarks: _navigateToRemarks,
        onGoToProfile: _navigateToProfile,
      ),
      CustomerRemarksTab(profile: _profile!, onRefresh: _loadProfile),
      CustomerDocumentsTab(profile: _profile!),
      CustomerProfileTab(profile: _profile!),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          _tabLabels[_currentIndex],
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _handleLogout,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.logout_rounded, color: Colors.red, size: 18),
                    const SizedBox(width: 6),
                    Text('Logout',
                        style: GoogleFonts.poppins(
                            color: Colors.red,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: _buildBottomNav(hasPendingDocs, hasAdminRemarks),
    );
  }


  Widget _buildBottomNav(bool hasPendingDocs, bool hasAdminRemarks) {
    final items = [
      const _NavItem(icon: Icons.home_rounded, label: 'Dashboard', index: 0, hasBadge: false),
      _NavItem(icon: Icons.chat_bubble_rounded, label: 'Remarks', index: 1, hasBadge: hasAdminRemarks),
      _NavItem(icon: Icons.description_rounded, label: 'Documents', index: 2, hasBadge: hasPendingDocs),
      const _NavItem(icon: Icons.person_rounded, label: 'Profile', index: 3, hasBadge: false),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: items.map((item) => _buildNavItem(item)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(_NavItem item) {
    final isSelected = _currentIndex == item.index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabTapped(item.index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    item.icon,
                    size: 22,
                    color: isSelected ? Colors.white : Colors.grey.shade400,
                  ),
                  if (item.hasBadge)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              if (isSelected) ...[
                const SizedBox(height: 4),
                Text(
                  item.label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final int index;
  final bool hasBadge;
  const _NavItem({required this.icon, required this.label, required this.index, required this.hasBadge});
}
