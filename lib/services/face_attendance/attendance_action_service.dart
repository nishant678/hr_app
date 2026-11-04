import 'package:flutter/material.dart';
import 'package:hr_app/repository/attendance_api/attendance_api_repository.dart';
import 'package:hr_app/repository/attendance_api/attendance_http_api_repository.dart';
import 'package:hr_app/services/master_data/master_data_service.dart';
import 'package:hr_app/view/face_checkin/face_check_in_screen.dart';

/// Shared by Home and Attendance; no screen can accidentally bypass policy.
class AttendanceActionService {
  AttendanceActionService({
    AttendanceApiRepository? attendance,
    MasterDataService? masterData,
  }) : _attendance = attendance ?? AttendanceHttpApiRepository(),
       _masterData = masterData ?? MasterDataService();

  final AttendanceApiRepository _attendance;
  final MasterDataService _masterData;

  Future<bool> perform(
    BuildContext context, {
    required bool isCheckOut,
    double? latitude,
    double? longitude,
    String? locationAddress,
  }) async {
    final permissions = await _masterData.sync();
    if (!permissions.attendanceEnabled) {
      throw StateError('Attendance is not enabled for your company');
    }
    if (!context.mounted) return false;
    if (permissions.faceAttendance) {
      return await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => FaceCheckInScreen(
                isCheckOut: isCheckOut,
                latitude: latitude,
                longitude: longitude,
                locationAddress: locationAddress,
              ),
            ),
          ) ==
          true;
    }
    if (isCheckOut) {
      await _attendance.checkOut();
    } else {
      await _attendance.checkIn(
        latitude: latitude,
        longitude: longitude,
        locationAddress: locationAddress,
      );
    }
    return true;
  }
}
