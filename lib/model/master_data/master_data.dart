class MasterData {
  const MasterData({
    required this.userId,
    required this.companyId,
    required this.companyName,
    required this.attendance,
    required this.permissions,
  });

  final int userId;
  final int? companyId;
  final String? companyName;
  final Map<String, bool> attendance;
  final Map<String, bool> permissions;

  bool get faceAttendance => attendance['face_attendense'] == true;
  bool get attendanceEnabled => attendance['enabled'] == true;
  bool get taskEnabled => permissions['task'] == true;

  factory MasterData.fromJson(Map<String, dynamic> json) {
    final permissions = json['permissions'];
    final attendance = json['attendance'];
    if (json['userId'] is! int ||
        permissions is! Map ||
        permissions['task'] is! bool ||
        attendance is! Map ||
        attendance['face_attendense'] is! bool ||
        attendance['enabled'] is! bool) {
      throw const FormatException('Invalid master-data permissions');
    }
    return MasterData(
      userId: json['userId'],
      companyId: json['companyId'] as int?,
      companyName: json['companyName'] as String?,
      attendance: Map.unmodifiable(
        attendance.map((key, value) => MapEntry(key.toString(), value as bool)),
      ),
      permissions: Map.unmodifiable(
        permissions.map(
          (key, value) => MapEntry(key.toString(), value as bool),
        ),
      ),
    );
  }
}
