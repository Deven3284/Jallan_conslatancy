class ApplicationStatus {
  final int id;
  final String name;

  ApplicationStatus({required this.id, required this.name});

  factory ApplicationStatus.fromJson(Map<String, dynamic> json) {
    return ApplicationStatus(id: json['id'], name: json['name']);
  }
}