import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../services/statuses_service.dart';
import '../../models/customer_detail.dart';
import '../../models/application_status.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/shimmer_loader.dart';
import '../../utils/avatar_utils.dart';
import 'edit_customer_screen.dart';
import 'admin_dashboard_screen.dart';
import '../../utils/page_transitions.dart';

class CustomerDetailScreen extends StatefulWidget {
  final String customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _customersService = CustomersService();
  final _statusesService = StatusesService();
  final _remarksController = TextEditingController();

  CustomerDetail? _customer;
  List<ApplicationStatus> _statuses = [];
  bool _isLoading = true;
  bool _isSavingRemarks = false;
  bool _isSavingStatus = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final token = context.read<AuthService>().accessToken!;
    try {
      final results = await Future.wait([
        _customersService.fetchCustomerDetail(token: token, id: widget.customerId),
        _statusesService.fetchStatuses(token: token),
      ]);
      setState(() {
        _customer = results[0] as CustomerDetail;
        _statuses = results[1] as List<ApplicationStatus>;
        _remarksController.text = _customer!.adminRemarks ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to load: $e')));
      }
    }
  }

  Future<void> _handleStatusChange(int newStatusId) async {
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add a note (optional)'),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'e.g. Bank confirmed receipt'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Update Status'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSavingStatus = true);
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.updateStatus(
        token: token,
        id: widget.customerId,
        statusId: newStatusId,
        note: noteController.text.trim(),
      );
      await _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Status updated')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      setState(() => _isSavingStatus = false);
    }
  }

  Future<void> _handleSaveRemarks() async {
    setState(() => _isSavingRemarks = true);
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.updateAdminRemarks(
        token: token,
        id: widget.customerId,
        remarks: _remarksController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Remarks saved')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      setState(() => _isSavingRemarks = false);
    }
  }

  Future<void> _handleAddDocument() async {
    final nameController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Required Document'),
        content: TextField(
          controller: nameController,
          decoration:
              const InputDecoration(hintText: 'e.g. Latest ITR'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (confirmed != true || nameController.text.trim().isEmpty) return;
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.addDocument(
          token: token,
          id: widget.customerId,
          documentName: nameController.text.trim());
      await _loadAll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _handleMarkReceived(String docId) async {
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.markDocumentReceived(
          token: token, id: widget.customerId, docId: docId);
      await _loadAll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _handleMarkUnreceived(String docId) async {
    final token = context.read<AuthService>().accessToken!;
    try {
      await _customersService.markDocumentUnreceived(
          token: token, id: widget.customerId, docId: docId);
      await _loadAll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _handleDeleteDocument(
      String docId, String documentName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text(
            'Remove "$documentName" from this customer\'s required documents? This cannot be undone.'),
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
      await _customersService.deleteDocument(
          token: token, id: widget.customerId, docId: docId);
      await _loadAll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _handleDeleteCustomer() async {
    if (_customer == null) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Customer?'),
        content: Text(
            'Do you want to delete "${_customer!.fullName}"? This will permanently erase their data and cannot be undone.'),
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
      await _customersService.deleteCustomer(
          token: token, id: widget.customerId);
      if (mounted) {
        // Pop the screen back to dashboard/overview
        Navigator.pop(context, true); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Customer Detail')),
        body: const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_customer == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Customer Detail')),
        body: Center(
          child: Text('Customer not found',
              style: GoogleFonts.poppins(
                  color: AppColors.textSecondary)),
        ),
      );
    }

    final c = _customer!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadAll,
        child: CustomScrollView(
          slivers: [
            // ── Hero App Bar ────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  padding: const EdgeInsets.only(right: 8),
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.delete_rounded,
                        color: AppColors.error, size: 20),
                  ),
                  onPressed: _handleDeleteCustomer,
                ),
                IconButton(
                  padding: const EdgeInsets.only(right: 16),
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      fadeSlideRoute(EditCustomerScreen(customer: c)),
                    );
                    if (updated == true) _loadAll();
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
                  color: AppColors.primary,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AvatarUtils.getColor(c.fullName),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 2.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              AvatarUtils.getInitials(c.fullName),
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.firmName?.isNotEmpty == true
                                      ? c.firmName!
                                      : c.fullName,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (c.firmName?.isNotEmpty == true &&
                                    c.firmName != c.fullName) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    c.fullName,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                const SizedBox(height: 8),
                                StatusBadge(statusName: c.currentStatus.name),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── Info Card ───────────────────────────────
                  PremiumCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _infoRow(Icons.phone_outlined, 'Phone', c.phoneNumber, iconColor: Colors.blue),
                        _infoRow(Icons.cake_outlined, 'Date of Birth',
                            c.dateOfBirth != null
                                ? '${c.dateOfBirth!.day}/${c.dateOfBirth!.month}/${c.dateOfBirth!.year}'
                                : '—', iconColor: Colors.purple),
                        _infoRow(Icons.business_outlined, 'Firm Name',
                            c.firmName ?? '—', iconColor: Colors.orange),
                        _infoRow(Icons.currency_rupee_rounded, 'Loan Amount',
                            c.loanAmount ?? '—', iconColor: Colors.green),
                        _infoRow(Icons.account_balance_outlined, 'Bank',
                            c.bankName ?? '—', iconColor: Colors.indigo),
                        _infoRow(Icons.person_outline_rounded, 'Executive',
                            c.caseHandlingExecutive ?? '—', iconColor: Colors.teal),
                        _infoRow(Icons.supervisor_account_outlined, 'HOD',
                            c.hod ?? '—', iconColor: Colors.brown),
                        _infoRow(Icons.event_outlined, 'Customer Deadline',
                            c.customerDeadline != null
                                ? '${c.customerDeadline!.day}/${c.customerDeadline!.month}/${c.customerDeadline!.year}'
                                : '—', iconColor: Colors.red),
                        _infoRow(Icons.event_available_outlined,
                            'Internal Deadline',
                            c.internalDeadline != null
                                ? '${c.internalDeadline!.day}/${c.internalDeadline!.month}/${c.internalDeadline!.year}'
                                : '—',
                            isLast: true, iconColor: Colors.pink),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Status Update ────────────────────────────
                  SectionHeader(title: 'Update Status'),
                  const SizedBox(height: 8),
                  PremiumCard(
                    padding: const EdgeInsets.all(16),
                    child: DropdownButtonFormField<int>(
                      value: c.currentStatus.id,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.tune_rounded, size: 20),
                        labelText: 'Application Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses
                          .map((s) => DropdownMenuItem(
                              value: s.id, child: Text(s.name)))
                          .toList(),
                      onChanged: _isSavingStatus
                          ? null
                          : (value) {
                              if (value != null &&
                                  value != c.currentStatus.id) {
                                _handleStatusChange(value);
                              }
                            },
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Pending Documents ────────────────────────
                  SectionHeader(
                    title: 'Pending Documents',
                    trailing: TextButton.icon(
                      onPressed: _handleAddDocument,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: Text('Add',
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (c.pendingDocuments.isEmpty)
                      PremiumCard(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.folder_open_outlined,
                                  color: Colors.amber, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Text('No documents requested',
                                style: GoogleFonts.poppins(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                          ],
                        ),
                      )
                  else
                    ...c.pendingDocuments.map((doc) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PremiumCard(
                            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: doc.status == 'received'
                                        ? AppColors.successLight
                                        : AppColors.warningLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    doc.status == 'received'
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.description_outlined,
                                    size: 18,
                                    color: doc.status == 'received'
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    doc.documentName,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary),
                                  ),
                                ),
                                if (doc.status == 'received')
                                  TextButton(
                                    onPressed: () =>
                                        _handleMarkUnreceived(doc.id),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.success,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                    ),
                                    child: Text('Received ✓',
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  )
                                else
                                  TextButton(
                                    onPressed: () =>
                                        _handleMarkReceived(doc.id),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                    ),
                                    child: Text('Mark Received',
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                InkWell(
                                  onTap: () => _handleDeleteDocument(
                                      doc.id, doc.documentName),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: AppColors.error
                                            .withValues(alpha: 0.7)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  const SizedBox(height: 20),

                  // ── Admin Remarks ───────────────────────────
                  SectionHeader(title: 'Admin Remarks'),
                  const SizedBox(height: 8),
                  PremiumCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _remarksController,
                          maxLines: 3,
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Internal notes about this case',
                            prefixIcon: Icon(Icons.edit_note_rounded, color: Colors.teal),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                _isSavingRemarks ? null : _handleSaveRemarks,
                            child: _isSavingRemarks
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Text('Save Remarks'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Customer Remarks ─────────────────────────
                  SectionHeader(title: 'Customer Remarks'),
                  const SizedBox(height: 8),
                  PremiumCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded,
                              size: 18, color: Colors.blue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            c.customerRemarks?.isNotEmpty == true
                                ? c.customerRemarks!
                                : 'No remarks from customer yet',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              color: c.customerRemarks?.isNotEmpty == true
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                              fontStyle: c.customerRemarks?.isNotEmpty == true
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value,
      {bool isLast = false, Color? iconColor}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: (iconColor ?? AppColors.textSecondary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: iconColor ?? AppColors.textSecondary),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                      fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}