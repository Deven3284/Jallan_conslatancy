import 'application_status.dart';

class Customer {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? firmName;
  final String? loanAmount;
  final String? bankName;
  final ApplicationStatus currentStatus;
  final String? caseHandlingExecutive;
  final String? hod;
  final DateTime? customerDeadline;

  Customer({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.firmName,
    this.loanAmount,
    this.bankName,
    required this.currentStatus,
    this.caseHandlingExecutive,
    this.hod,
    this.customerDeadline,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      firmName: json['firmName'],
      loanAmount: json['loanAmount']?.toString(),
      bankName: json['bankName'],
      currentStatus: ApplicationStatus.fromJson(json['currentStatus']),
      caseHandlingExecutive: json['caseHandlingExecutive'],
      hod: json['hod'],
      customerDeadline: json['customerDeadline'] != null
          ? DateTime.parse(json['customerDeadline'])
          : null,
    );
  }
}