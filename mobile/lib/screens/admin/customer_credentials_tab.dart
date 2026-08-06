import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/shimmer_loader.dart';
import '../../utils/avatar_utils.dart';

class CustomerCredentialsTab extends StatefulWidget {
  const CustomerCredentialsTab({super.key});

  @override
  State<CustomerCredentialsTab> createState() => _CustomerCredentialsTabState();
}

class _CustomerCredentialsTabState extends State<CustomerCredentialsTab> {
  final _customersService = CustomersService();
  final _searchController = TextEditingController();
  List<_CredentialItem> _items = [];
  List<_CredentialItem> _filteredItems = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final token = context.read<AuthService>().accessToken!;
    try {
      final data = await _customersService.fetchAllCredentials(token: token);
      final items = data
          .map((cred) => _CredentialItem(
                id: cred['id'],
                fullName: cred['fullName'],
                firmName: cred['firmName'],
                username: cred['username'],
                password: cred['password'],
                isActive: cred['isActive'] ?? true,
              ))
          .toList();
      if (!mounted) return;
      setState(() {
        _items = items;
        _filteredItems = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _isLoading = false;
      });
    }
  }

  void _applySearch(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredItems = _items;
      } else {
        final lower = query.trim().toLowerCase();
        _filteredItems = _items
            .where((i) =>
                i.fullName.toLowerCase().contains(lower) ||
                (i.firmName?.toLowerCase().contains(lower) ?? false) ||
                i.username.toLowerCase().contains(lower))
            .toList();
      }
    });
  }

  Future<void> _handleResetPassword(_CredentialItem item) async {
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    bool showNew = false;
    bool showConfirm = false;
    String? errorText;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.lock_reset_rounded, color: AppColors.primary, size: 24),
              const SizedBox(width: 10),
              Text('Reset Password',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set a new password for ${item.fullName}',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              // New Password
              TextField(
                controller: newPassController,
                obscureText: !showNew,
                style: GoogleFonts.poppins(fontSize: 14),
                onChanged: (_) => setDialogState(() => errorText = null),
                decoration: InputDecoration(
                  labelText: 'New Password',
                  labelStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setDialogState(() => showNew = !showNew),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),
              // Confirm Password
              TextField(
                controller: confirmPassController,
                obscureText: !showConfirm,
                style: GoogleFonts.poppins(fontSize: 14),
                onChanged: (_) => setDialogState(() => errorText = null),
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  labelStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setDialogState(() => showConfirm = !showConfirm),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              if (errorText != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(errorText!,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                final newPass = newPassController.text.trim();
                final confirmPass = confirmPassController.text.trim();
                if (newPass.isEmpty) {
                  setDialogState(() => errorText = 'Please enter a new password.');
                  return;
                }
                if (newPass.length < 6) {
                  setDialogState(() => errorText = 'Password must be at least 6 characters.');
                  return;
                }
                if (newPass != confirmPass) {
                  setDialogState(() => errorText = 'Passwords do not match.');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text('Update', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.resetPassword(
        token: token,
        id: item.id,
        newPassword: newPassController.text.trim(),
      );
      await _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label copied')));
  }

  void _copySummary(_CredentialItem item) {
    final text =
        'Username: ${item.username}\nPassword: ${item.password ?? "Not set"}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Credentials copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Search Bar ──────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15), width: 1),
            ),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Search by name or username…',
                hintStyle: GoogleFonts.poppins(
                    color: Colors.white54, fontSize: 13.5),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Colors.white60, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            color: Colors.white60, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _applySearch('');
                        },
                      )
                    : null,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onChanged: (v) {
                setState(() {});
                _applySearch(v);
              },
            ),
          ),
        ),

        // ── List ────────────────────────────────────────
        Expanded(
          child: _isLoading
              ? const ShimmerLoader(itemCount: 5, itemHeight: 140)
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 16),
                            Text('Could not load credentials',
                                style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary)),
                            const SizedBox(height: 6),
                            Text(_error!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _loadAll,
                      child: _filteredItems.isEmpty
                          ? ListView(
                              children: [
                                const SizedBox(height: 80),
                                Icon(Icons.vpn_key_off_outlined,
                                    size: 52, color: AppColors.textMuted),
                                const SizedBox(height: 16),
                                Text('No customers found',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary)),
                              ],
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 24, 16, 100),
                              itemCount: _filteredItems.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _CredentialCard(
                                item: _filteredItems[index],
                                onResetPassword: () =>
                                    _handleResetPassword(_filteredItems[index]),
                                onCopy: _copyToClipboard,
                                onCopySummary: () =>
                                    _copySummary(_filteredItems[index]),
                              ),
                            ),
                    ),
        ),
      ],
    );
  }
}

class _CredentialItem {
  final String id;
  final String fullName;
  final String? firmName;
  final String username;
  final String? password;
  final bool isActive;

  _CredentialItem({
    required this.id,
    required this.fullName,
    this.firmName,
    required this.username,
    this.password,
    required this.isActive,
  });
}

class _CredentialCard extends StatefulWidget {
  final _CredentialItem item;
  final VoidCallback onResetPassword;
  final void Function(String text, String label) onCopy;
  final VoidCallback onCopySummary;

  const _CredentialCard({
    required this.item,
    required this.onResetPassword,
    required this.onCopy,
    required this.onCopySummary,
  });

  @override
  State<_CredentialCard> createState() => _CredentialCardState();
}

class _CredentialCardState extends State<_CredentialCard> {
  bool _reveal = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final initials = AvatarUtils.getInitials(item.fullName);

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AvatarUtils.getColor(item.fullName),
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.fullName,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.firmName != null)
                      Text(
                        item.firmName!,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
              // Active chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: item.isActive
                      ? AppColors.successLight
                      : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  item.isActive ? 'Active' : 'Inactive',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.isActive ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          // ── Username Row ───────────────────────────────
          _CredRow(
            label: 'Username',
            value: item.username,
            onCopy: () => widget.onCopy(item.username, 'Username'),
          ),
          const SizedBox(height: 8),

          // ── Password Row ───────────────────────────────
          Row(
            children: [
              Text('Password',
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500)),
              const SizedBox(width: 12),
              Expanded(
                child: item.password == null
                    ? Text('Not set',
                        style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: AppColors.textMuted,
                            fontStyle: FontStyle.italic))
                    : Text(
                        _reveal
                            ? item.password!
                            : '•' * item.password!.length.clamp(0, 12),
                        style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: _reveal ? 0 : 2),
                      ),
              ),
              if (item.password != null) ...[
                _IconBtn(
                  icon: _reveal
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  onTap: () => setState(() => _reveal = !_reveal),
                ),
                _IconBtn(
                  icon: Icons.copy_outlined,
                  onTap: () => widget.onCopy(item.password!, 'Password'),
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),

          // ── Action Buttons ─────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onResetPassword,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(
                    item.password == null ? 'Set Password' : 'Reset',
                    style: GoogleFonts.poppins(
                        fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    side: const BorderSide(color: AppColors.border),
                    foregroundColor: AppColors.textPrimary,
                  ),
                ),
              ),
              if (item.password != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onCopySummary,
                    icon: const Icon(Icons.share_outlined, size: 16),
                    label: Text(
                      'Copy All',
                      style: GoogleFonts.poppins(
                          fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CredRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onCopy;

  const _CredRow(
      {required this.label, required this.value, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis),
        ),
        _IconBtn(icon: Icons.copy_outlined, onTap: onCopy),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 17, color: AppColors.textSecondary),
      ),
    );
  }
}