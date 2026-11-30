class ManagerLevel {
  const ManagerLevel({
    required this.fullname,
    required this.level,
    required this.email,
  });

  final String fullname;
  final String level;
  final String email;

  factory ManagerLevel.fromJson(Map<String, dynamic> json) => ManagerLevel(
        fullname: (json['fullname'] ?? json['pic_employee_fullname'] ?? '')
            .toString(),
        level: (json['level'] ?? json['pic_employee_level'] ?? '').toString(),
        email: (json['email'] ?? json['pic_employee_email'] ?? '').toString(),
      );
}

class ProfileData {
  const ProfileData({
    required this.username,
    required this.fullname,
    required this.email,
    this.employeeId,
    this.division,
    this.managers = const [],
  });

  final String username;
  final String fullname;
  final String email;
  final String? employeeId;
  final String? division;
  final List<ManagerLevel> managers;

  factory ProfileData.fromJson(Map<String, dynamic> json, {
    List<ManagerLevel> managers = const [],
  }) {
    final user = json['user'] is Map
        ? (json['user'] as Map).cast<String, dynamic>()
        : json;
    final rawManagers = json['managers'];
    final parsed = managers.isNotEmpty
        ? managers
        : (rawManagers is List
            ? rawManagers
                .whereType<Map>()
                .map((e) => ManagerLevel.fromJson(e.cast<String, dynamic>()))
                .toList()
            : const <ManagerLevel>[]);
    return ProfileData(
      username: (user['username'] ?? '').toString(),
      fullname: (user['fullname'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      employeeId: user['employeeId']?.toString(),
      division: user['division']?.toString(),
      managers: parsed,
    );
  }
}
