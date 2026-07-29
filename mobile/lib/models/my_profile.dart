class MyPendingDocument {
  final String documentName;
  final String status;

  MyPendingDocument({required this.documentName, required this.status});

  factory MyPendingDocument.fromJson(Map<String, dynamic> json) {
    return MyPendingDocument(documentName: json['documentName'], status: json['status']);
  }
}

class MyProfile {
  final String fullName;
  final String phoneNumber;
  final DateTime? dateOfBirth;
  final String? firmName;
  final String? loanAmount;
  final String? bankName;
  final String? caseHandlingExecutive;
  final String? hod;
  final String currentStatus;
  final List<MyPendingDocument> pendingDocuments;
  final DateTime? customerDeadline;
  final DateTime? internalDeadline;
  final String? adminRemarks;
  final String? customerRemarks;

  MyProfile({
    required this.fullName,
    required this.phoneNumber,
    this.dateOfBirth,
    this.firmName,
    this.loanAmount,
    this.bankName,
    this.caseHandlingExecutive,
    this.hod,
    required this.currentStatus,
    required this.pendingDocuments,
    this.customerDeadline,
    this.internalDeadline,
    this.adminRemarks,
    this.customerRemarks,
  });

  factory MyProfile.fromJson(Map<String, dynamic> json) {
    return MyProfile(
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
      firmName: json['firmName'],
      loanAmount: json['loanAmount']?.toString(),
      bankName: json['bankName'],
      caseHandlingExecutive: json['caseHandlingExecutive'],
      hod: json['hod'],
      currentStatus: json['currentStatus'],
      pendingDocuments: (json['pendingDocuments'] as List<dynamic>? ?? [])
          .map((d) => MyPendingDocument.fromJson(d))
          .toList(),
      customerDeadline: json['customerDeadline'] != null ? DateTime.parse(json['customerDeadline']) : null,
      internalDeadline: json['internalDeadline'] != null ? DateTime.parse(json['internalDeadline']) : null,
      adminRemarks: json['adminRemarks'],
      customerRemarks: json['customerRemarks'],
    );
  }
}