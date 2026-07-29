class PendingDocument {
  final String id;
  final String documentName;
  final String status;

  PendingDocument({required this.id, required this.documentName, required this.status});

  factory PendingDocument.fromJson(Map<String, dynamic> json) {
    return PendingDocument(
      id: json['id'],
      documentName: json['documentName'],
      status: json['status'],
    );
  }
}