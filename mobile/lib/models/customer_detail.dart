import 'application_status.dart';
import 'pending_document.dart';

class CustomerDetail {
  final String id;
  final String fullName;
  final String phoneNumber;
  final DateTime? dateOfBirth;
  final String? firmName;
  final String? loanAmount;
  final String? bankName;
  final ApplicationStatus currentStatus;
  final String? caseHandlingExecutive;
  final String? hod;
  final DateTime? customerDeadline;
  final DateTime? internalDeadline;
  final String? adminRemarks;
  final String? customerRemarks;
  final List<PendingDocument> pendingDocuments;

  CustomerDetail({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.dateOfBirth,
    this.firmName,
    this.loanAmount,
    this.bankName,
    required this.currentStatus,
    this.caseHandlingExecutive,
    this.hod,
    this.customerDeadline,
    this.internalDeadline,
    this.adminRemarks,
    this.customerRemarks,
    required this.pendingDocuments,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    return CustomerDetail(
      id: json['id'],
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
      firmName: json['firmName'],
      loanAmount: json['loanAmount']?.toString(),
      bankName: json['bankName'],
      currentStatus: ApplicationStatus.fromJson(json['currentStatus']),
      caseHandlingExecutive: json['caseHandlingExecutive'],
      hod: json['hod'],
      customerDeadline: json['customerDeadline'] != null ? DateTime.parse(json['customerDeadline']) : null,
      internalDeadline: json['internalDeadline'] != null ? DateTime.parse(json['internalDeadline']) : null,
      adminRemarks: json['adminRemarks'],
      customerRemarks: json['customerRemarks'],
      pendingDocuments: (json['pendingDocuments'] as List<dynamic>? ?? [])
          .map((d) => PendingDocument.fromJson(d))
          .toList(),
    );
  }
}