import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/section_header.dart';
import '../../utils/validators.dart';

class CreateCustomerScreen extends StatefulWidget {
  const CreateCustomerScreen({super.key});

  @override
  State<CreateCustomerScreen> createState() => _CreateCustomerScreenState();
}

class _CreateCustomerScreenState extends State<CreateCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _firmNameController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _executiveController = TextEditingController();
  final _hodController = TextEditingController();

  final _customersService = CustomersService();

  DateTime? _customerDeadline;
  DateTime? _internalDeadline;
  DateTime? _dateOfBirth;
  bool _isSubmitting = false;
  bool _showDeadlineErrors = false;

  Future<void> _pickDate({required bool isCustomerDeadline}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 14)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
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
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 30)),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  void _showTopSnackbar(String message, {bool isError = true}) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isError ? const Color(0xFFB71C1C) : const Color(0xFF1B5E20),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                Icon(
                  isError ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 4), () => overlayEntry.remove());
  }

  Future<void> _handleSubmit() async {
    // Collect all missing/invalid fields
    final List<String> missingFields = [];

    if (_fullNameController.text.trim().isEmpty) {
      missingFields.add('Full Name');
    }
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      missingFields.add('Phone Number');
    } else if (phone.length != 10 ||
        !RegExp(r'^[0-9]+$').hasMatch(phone) ||
        !RegExp(r'^[6-9]').hasMatch(phone)) {
      missingFields.add('Phone Number (10 digits, must start with 6, 7, 8 or 9)');
    }
    if (_firmNameController.text.trim().isEmpty) {
      missingFields.add('Firm Name');
    }
    if (_loanAmountController.text.trim().isEmpty) {
      missingFields.add('Loan Amount');
    }
    if (_bankNameController.text.trim().isEmpty) {
      missingFields.add('Bank Name');
    }
    if (_executiveController.text.trim().isEmpty) {
      missingFields.add('Case Handling Executive');
    }
    if (_hodController.text.trim().isEmpty) {
      missingFields.add('HOD');
    }
    if (_customerDeadline == null) {
      missingFields.add('Customer Deadline');
    }
    if (_internalDeadline == null) {
      missingFields.add('Internal Deadline');
    }

    if (missingFields.isNotEmpty) {
      _showTopSnackbar(
        missingFields.length == 1
            ? '${missingFields[0]} is required.'
            : '${missingFields.length} required fields are missing:\n${missingFields.map((f) => '• $f').join('\n')}',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final token = context.read<AuthService>().accessToken!;

    final payload = <String, dynamic>{
      'fullName': Validators.normalizeSpaces(_fullNameController.text),
      'phoneNumber': _phoneController.text.trim(),
      if (_dateOfBirth != null) 'dateOfBirth': _dateOfBirth!.toIso8601String(),
      if (_firmNameController.text.trim().isNotEmpty)
        'firmName': _firmNameController.text.trim(),
      if (_loanAmountController.text.trim().isNotEmpty)
        'loanAmount': double.tryParse(_loanAmountController.text.trim()),
      if (_bankNameController.text.trim().isNotEmpty)
        'bankName': _bankNameController.text.trim(),
      if (_executiveController.text.trim().isNotEmpty)
        'caseHandlingExecutive':
            Validators.normalizeSpaces(_executiveController.text),
      if (_hodController.text.trim().isNotEmpty)
        'hod': Validators.normalizeSpaces(_hodController.text),
      if (_customerDeadline != null)
        'customerDeadline': _customerDeadline!.toIso8601String(),
      if (_internalDeadline != null)
        'internalDeadline': _internalDeadline!.toIso8601String(),
    };

    try {
      final result =
          await _customersService.createCustomer(token: token, payload: payload);
      setState(() => _isSubmitting = false);

      if (!mounted) return;
      final credentials = result['credentials'];

      // Show success snackbar at top
      _showTopSnackbar('Customer created successfully! 🎉', isError: false);

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
              const SizedBox(width: 8),
              Text('Customer Created 🎉',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Share these login credentials with the customer. This is shown only once.',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                        'Username: ${credentials['username']}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 6),
                    SelectableText(
                        'Password: ${credentials['password']}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              child: Text('Done',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        _showTopSnackbar(e.toString());
      }
    }
  }

  String _fmtDate(DateTime? d) =>
      d == null ? 'Not set' : '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Customer')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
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
                    iconColor: Colors.blue,
                    validator: Validators.validateFullName,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _phoneController,
                    label: 'Phone Number *',
                    icon: Icons.phone_outlined,
                    iconColor: Colors.green,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: Validators.validatePhoneNumber,
                  ),
                  const SizedBox(height: 14),
                  _dateTile(
                    label: 'Date of Birth',
                    icon: Icons.cake_outlined,
                    iconColor: Colors.purple,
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
                    label: 'Firm Name *',
                    icon: Icons.business_outlined,
                    iconColor: Colors.orange,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _loanAmountController,
                    label: 'Loan Amount *',
                    icon: Icons.currency_rupee_rounded,
                    iconColor: Colors.teal,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: Validators.validateLoanAmount,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _bankNameController,
                    label: 'Bank Name *',
                    icon: Icons.account_balance_outlined,
                    iconColor: Colors.indigo,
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
                    label: 'Case Handling Executive *',
                    icon: Icons.person_pin_outlined,
                    iconColor: Colors.brown,
                    validator: Validators.validateExecutive,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _hodController,
                    label: 'HOD *',
                    icon: Icons.supervisor_account_outlined,
                    iconColor: Colors.pink,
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
                    iconColor: Colors.red,
                    value: _customerDeadline == null
                        ? (_showDeadlineErrors ? 'Required' : 'Not set')
                        : _fmtDate(_customerDeadline),
                    hasError: _customerDeadline == null && _showDeadlineErrors,
                    onTap: () => _pickDate(isCustomerDeadline: true),
                  ),
                  const SizedBox(height: 4),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 4),
                  _dateTile(
                    label: 'Internal Deadline *',
                    icon: Icons.event_available_outlined,
                    iconColor: Colors.deepOrange,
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
                  : const Text('Create Customer'),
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
    Color? iconColor,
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
        prefixIcon: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required IconData icon,
    Color? iconColor,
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
            Icon(icon, size: 20, color: iconColor ?? AppColors.textSecondary),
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
                      color: hasError ? AppColors.error : AppColors.textPrimary,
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