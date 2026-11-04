import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_app/bloc/location_bloc/location_bloc.dart';
import 'package:hr_app/configs/theme/app_colors.dart';
import 'package:hr_app/services/session_manager/session_controller.dart';
import 'package:hr_app/services/master_data/master_data_service.dart';
import 'package:hr_app/view/bottombar/bottom_navigation_bar.dart';
import 'package:hr_app/view/login/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _navigate();
  }

  _requestLocationPermission() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationBloc>().add(const RequestLocationPermission());
    });
  }

  _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    await SessionController().getUserFromPreference();
    if (SessionController.isLogin == true) {
      try {
        await MasterDataService().sync();
      } catch (e) {
        // Attendance always refreshes policy before submitting, so stale cache
        // cannot bypass a newly enabled face-verification requirement.
        debugPrint('Master data refresh deferred: $e');
      }
    }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SessionController.isLogin == true
            ? const BottomBar()
            : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100.w,
              height: 90.h,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Center(
                child: Image.asset(
                  'assets/work_book_icon.png',
                  width: 60.w,
                  height: 60.h,
                ),
              ),
            ),
            SizedBox(height: 30.h),
            Text(
              'Work Book',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'Human Resource Management',
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.7),
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
