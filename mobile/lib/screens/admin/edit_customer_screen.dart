import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../models/customer_detail.dart';
import '../../utils/validators.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/section_header.dart';
import '../../theme/app_theme.dart';

class EditCustomerScreen extends StatefulWidget {
  final CustomerDetail customer;
  const EditCustomerScreen({super.key, required this.customer});

  @override
  State<EditCustomerScreen> createState() => _EditCustomerScreenState();
}

class _EditCustomerScreenState extends State<EditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _firmNameController;
  late final TextEditingController _loanAmountController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _executiveController;
  late final TextEditingController _hodController;

  final _customersService = CustomersService();
  DateTime? _customerDeadline;
  DateTime? _internalDeadline;
  DateTime? _dateOfBirth;
  bool _isSubmitting = false;
  bool _showDeadlineErrors = false;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _fullNameController = TextEditingController(text: c.fullName);
    _phoneController = TextEditingController(text: c.phoneNumber);
    _dateOfBirth = c.dateOfBirth;
    _firmNameController = TextEditingController(text: c.firmName ?? '');
    _loanAmountController = TextEditingController(text: c.loanAmount ?? '');
    _bankNameController = TextEditingController(text: c.bankName ?? '');
    _executiveController =
        TextEditingController(text: c.caseHandlingExecutive ?? '');
    _hodController = TextEditingController(text: c.hod ?? '');
    _customerDeadline = c.customerDeadline;
    _internalDeadline = c.internalDeadline;
  }

  Future<void> _pickDate({required bool isCustomerDeadline}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          (isCustomerDeadline ? _customerDeadline : _internalDeadline) ??
              DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        if (isCustomerDeadline) {
          _customerDeadline = picked;
        } else {
          _internalDeadline = picked;
        }
      });
    }
  }

  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _dateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 30)),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _handleSubmit() async {
    setState(() => _showDeadlineErrors = true);
    if (!_formKey.currentState!.validate()) return;
    if (_customerDeadline == null || _internalDeadline == null) return;

    setState(() => _isSubmitting = true);
    final token = context.read<AuthService>().accessToken!;

    final payload = <String, dynamic>{
      'fullName': Validators.normalizeSpaces(_fullNameController.text),
      'phoneNumber': _phoneController.text.trim(),
      if (_dateOfBirth != null) 'dateOfBirth': _dateOfBirth!.toIso8601String(),
      'firmName': _firmNameController.text.trim(),
      if (_loanAmountController.text.trim().isNotEmpty)
        'loanAmount': double.tryParse(_loanAmountController.text.trim()),
      'bankName': _bankNameController.text.trim(),
      'caseHandlingExecutive':
          Validators.normalizeSpaces(_executiveController.text),
      'hod': Validators.normalizeSpaces(_hodController.text),
      if (_customerDeadline != null)
        'customerDeadline': _customerDeadline!.toIso8601String(),
      if (_internalDeadline != null)
        'internalDeadline': _internalDeadline!.toIso8601String(),
    };

    try {
      await _customersService.updateProfile(
          token: token, id: widget.customer.id, payload: payload);
      setState(() => _isSubmitting = false);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  String _fmtDate(DateTime? d) =>
      d == null ? 'Not set' : '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Edit Customer')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
          children: [
            // ── Personal Info ────────────────────────────
            SectionHeader(title: 'Personal Information'),
            const SizedBox(height: 10),
            PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _field(
                    controller: _fullNameController,
                    label: 'Full Name *',
                    icon: Icons.person_outline_rounded,
                    validator: Validators.validateFullName,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _phoneController,
                    label: 'Phone Number *',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: Validators.validatePhoneNumber,
                  ),
                  const SizedBox(height: 14),
                  _dateTile(
                    label: 'Date of Birth',
                    icon: Icons.cake_outlined,
                    value: _fmtDate(_dateOfBirth),
                    onTap: _pickDateOfBirth,
                    required: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Loan Details ─────────────────────────────
            SectionHeader(title: 'Loan Details'),
            const SizedBox(height: 10),
            PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _field(
                    controller: _firmNameController,
                    label: 'Firm Name',
                    icon: Icons.business_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _loanAmountController,
                    label: 'Loan Amount',
                    icon: Icons.currency_rupee_rounded,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: Validators.validateLoanAmount,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _bankNameController,
                    label: 'Bank Name',
                    icon: Icons.account_balance_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Team ─────────────────────────────────────
            SectionHeader(title: 'Team Assignment'),
            const SizedBox(height: 10),
            PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _field(
                    controller: _executiveController,
                    label: 'Case Handling Executive',
                    icon: Icons.person_pin_outlined,
                    validator: Validators.validateExecutive,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _hodController,
                    label: 'HOD',
                    icon: Icons.supervisor_account_outlined,
                    validator: Validators.validateHod,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Deadlines ────────────────────────────────
            SectionHeader(title: 'Deadlines'),
            const SizedBox(height: 10),
            PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _dateTile(
                    label: 'Customer Deadline *',
                    icon: Icons.event_outlined,
                    value: _customerDeadline == null
                        ? (_showDeadlineErrors ? 'Required' : 'Not set')
                        : _fmtDate(_customerDeadline),
                    hasError: _customerDeadline == null && _showDeadlineErrors,
                    onTap: () => _pickDate(isCustomerDeadline: true),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _dateTile(
                    label: 'Internal Deadline *',
                    icon: Icons.event_available_outlined,
                    value: _internalDeadline == null
                        ? (_showDeadlineErrors ? 'Required' : 'Not set')
                        : _fmtDate(_internalDeadline),
                    hasError: _internalDeadline == null && _showDeadlineErrors,
                    onTap: () => _pickDate(isCustomerDeadline: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            GradientButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required IconData icon,
    required String value,
    required VoidCallback onTap,
    bool hasError = false,
    bool required = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color:
                          hasError ? AppColors.error : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
