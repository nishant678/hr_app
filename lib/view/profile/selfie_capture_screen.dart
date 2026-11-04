import 'package:flutter/material.dart';
import 'package:hr_app/view/face_checkin/face_check_in_screen.dart';

/// Use the same live camera guidance for profile enrollment and attendance.
class SelfieCaptureScreen extends StatelessWidget {
  const SelfieCaptureScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const FaceCheckInScreen(captureOnly: true);
}
