class StaffProfile {
  final String id;
  final String fullName;

  StaffProfile({required this.id, required this.fullName});

  factory StaffProfile.fromJson(Map<String, dynamic> json) {
    return StaffProfile(id: json['id'], fullName: json['fullName']);
  }
}