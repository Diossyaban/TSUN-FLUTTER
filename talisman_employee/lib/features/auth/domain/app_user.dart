class AppUser {
  const AppUser({
    required this.username,
    required this.fullname,
    required this.email,
    this.employeeId,
    this.division,
    this.roleId,
  });

  final String username;
  final String fullname;
  final String email;
  final String? employeeId;
  final String? division;
  final int? roleId;

  String get initials {
    final parts =
        fullname.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'fullname': fullname,
        'email': email,
        'employeeId': employeeId,
        'division': division,
        'roleId': roleId,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        username: (json['username'] ?? '').toString(),
        fullname: (json['fullname'] ?? json['name'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        employeeId: json['employeeId']?.toString(),
        division: json['division']?.toString(),
        roleId: json['roleId'] is num
            ? (json['roleId'] as num).toInt()
            : int.tryParse('${json['roleId'] ?? ''}'),
      );

  AppUser copyWith({
    String? username,
    String? fullname,
    String? email,
    String? employeeId,
    String? division,
    int? roleId,
  }) =>
      AppUser(
        username: username ?? this.username,
        fullname: fullname ?? this.fullname,
        email: email ?? this.email,
        employeeId: employeeId ?? this.employeeId,
        division: division ?? this.division,
        roleId: roleId ?? this.roleId,
      );
}
