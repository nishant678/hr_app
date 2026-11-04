import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_app/configs/theme/app_colors.dart';
import 'package:hr_app/configs/theme/app_dimensions.dart';
import 'package:hr_app/configs/theme/app_text_styles.dart';
import 'package:hr_app/services/master_data/master_data_service.dart';

class SyncMasterDataButton extends StatefulWidget {
  const SyncMasterDataButton({super.key});

  @override
  State<SyncMasterDataButton> createState() => _SyncMasterDataButtonState();
}

class _SyncMasterDataButtonState extends State<SyncMasterDataButton> {
  bool _syncing = false;
  String? _status;

  Future<void> _sync() async {
    if (_syncing) return;
    setState(() {
      _syncing = true;
      _status = null;
    });
    try {
      await MasterDataService().sync();
      if (!mounted) return;
      setState(() => _status = 'Master data updated');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Master data synced successfully')),
        );
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Sync failed. Tap to retry.');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Master data sync failed: $error')),
        );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _syncing
          ? SizedBox(
              width: 24.sp,
              height: 24.sp,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.sync, color: AppColors.textSecondary, size: 24.sp),
      title: Text(
        _syncing ? 'Syncing Master Data…' : 'Sync Master Data',
        style: AppTextStyles.labelM.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: _status == null ? null : Text(_status!),
      enabled: !_syncing,
      onTap: _syncing ? null : _sync,
      dense: true,
      horizontalTitleGap: 4.w,
      contentPadding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
    );
  }
}
