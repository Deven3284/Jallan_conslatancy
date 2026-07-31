import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../models/customer.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/shimmer_loader.dart';
import '../../widgets/premium_card.dart';
import '../../utils/avatar_utils.dart';
import 'customer_detail_screen.dart';
import '../../utils/page_transitions.dart';

class CustomerDetailsTab extends StatefulWidget {
  const CustomerDetailsTab({super.key});

  @override
  State<CustomerDetailsTab> createState() => CustomerDetailsTabState();
}

class CustomerDetailsTabState extends State<CustomerDetailsTab> {
  final _customersService = CustomersService();
  final _searchController = TextEditingController();
  late Future<List<Customer>> _customersFuture;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  void reload() {
    _loadCustomers(search: _searchController.text.trim());
  }

  void _loadCustomers({String? search}) {
    final token = context.read<AuthService>().accessToken!;
    setState(() {
      _customersFuture =
          _customersService.fetchCustomers(token: token, search: search);
    });
  }

  Future<void> _handleDeleteCustomer(Customer c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Customer?'),
        content: Text(
            'Do you want to delete "${c.fullName}"? This will permanently erase their data and cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.deleteCustomer(token: token, id: c.id);
      _loadCustomers(search: _searchController.text.trim());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      }
    }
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
              border:
                  Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1),
            ),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(
                  color: Colors.white, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Search by name or firm…',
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
                          _loadCustomers();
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
                if (v.isEmpty) _loadCustomers();
              },
              onSubmitted: (v) => _loadCustomers(search: v.trim()),
            ),
          ),
        ),

        // ── List ────────────────────────────────────────
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              _loadCustomers(search: _searchController.text.trim());
              await _customersFuture;
            },
            child: FutureBuilder<List<Customer>>(
              future: _customersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const ShimmerLoader(itemCount: 6, itemHeight: 95);
                }
                if (snapshot.hasError) {
                  return _EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Could not load customers',
                    subtitle: '${snapshot.error}',
                  );
                }
                final customers = snapshot.data ?? [];
                if (customers.isEmpty) {
                  return const _EmptyState(
                    icon: Icons.group_outlined,
                    title: 'No customers found',
                    subtitle: 'Try adjusting your search',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
                  itemCount: customers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final c = customers[index];
                    return _CustomerCard(
                      customer: c,
                      onDelete: () => _handleDeleteCustomer(c),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          fadeSlideRoute(
                              CustomerDetailScreen(customerId: c.id)),
                        );
                        _loadCustomers(
                            search: _searchController.text.trim());
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CustomerCard({required this.customer, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final initials = AvatarUtils.getInitials(c.fullName);

    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AvatarUtils.getColor(c.fullName),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.fullName,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(statusName: c.currentStatus.name),
                  ],
                ),
                if (c.firmName != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    c.firmName!,
                    style: GoogleFonts.poppins(
                        fontSize: 12.5, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (c.caseHandlingExecutive != null) ...[
                      const Icon(Icons.person_outline_rounded,
                          size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        c.caseHandlingExecutive!,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                    if (c.customerDeadline != null) ...[
                      const SizedBox(width: 14),
                      const Icon(Icons.event_outlined,
                          size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${c.customerDeadline!.day}/${c.customerDeadline!.month}/${c.customerDeadline!.year}',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.delete_rounded,
                color: AppColors.error, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        Icon(icon, size: 56, color: AppColors.textMuted),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }
}