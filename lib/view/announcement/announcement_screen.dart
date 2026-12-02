import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_app/configs/components/app_app_bar.dart';
import 'package:hr_app/configs/components/design/spec_shadows.dart';
import 'package:hr_app/configs/components/shimmer_loading.dart';
import 'package:hr_app/configs/theme/app_colors.dart';
import 'package:hr_app/configs/theme/app_dimensions.dart';
import 'package:hr_app/configs/theme/app_text_styles.dart';
import 'package:hr_app/model/announcement/announcement_model.dart';
import 'package:hr_app/repository/announcement_api/announcement_http_api_repository.dart';
import 'package:hr_app/utils/app_url.dart';
import 'package:intl/intl.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final _repo = AnnouncementHttpApiRepository();
  List<AnnouncementModel> _items = [];
  String _searchQuery = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await _repo.getActiveAnnouncements(
        limit: 50,
        forceRefresh: forceRefresh,
      );
      if (mounted) {
        setState(() {
          _items = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load announcements right now.';
          _loading = false;
        });
      }
    }
  }

  List<AnnouncementModel> get _filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.content.toLowerCase().contains(q) ||
          item.createdByName.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy, h:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  void _openAnnouncementDetail(AnnouncementModel item) {
    final resolvedImg = AppUrl.resolve(item.imageUrl);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Padding(
          padding: EdgeInsets.all(AppDimensions.paddingL),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              if (item.pinned)
                Align(
                  alignment: Alignment.centerLeft,
                  child: _pill(
                    'PINNED',
                    AppColors.error.withValues(alpha: 0.12),
                    AppColors.error,
                  ),
                ),
              if (item.title.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  item.title,
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              SizedBox(height: 6.h),
              Text(
                'By ${item.createdByName}${item.createdAt != null ? "  •  ${_formatDate(item.createdAt)}" : ""}',
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (resolvedImg.isNotEmpty) ...[
                SizedBox(height: 14.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.network(
                    resolvedImg,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ],
              if (item.content.isNotEmpty) ...[
                SizedBox(height: 14.h),
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(
                    item.content,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filteredItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Announcements'),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppDimensions.paddingL,
              12.h,
              AppDimensions.paddingL,
              8.h,
            ),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search company announcements...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: AppColors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 10.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadAnnouncements(forceRefresh: true),
              child: _loading
                  ? const AppShimmer(
                      child: ListShimmer(itemCount: 5, withBadge: true),
                    )
                  : _error != null
                  ? ListView(
                      children: [
                        SizedBox(height: 120.h),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 48.sp,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(height: 10.h),
                              Text(_error!, style: AppTextStyles.bodyM),
                            ],
                          ),
                        ),
                      ],
                    )
                  : visible.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: 120.h),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.campaign_outlined,
                                size: 56.sp,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'No announcements available',
                                style: AppTextStyles.bodyL.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: EdgeInsets.all(AppDimensions.paddingL),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final item = visible[index];
                        final resolvedImg = AppUrl.resolve(item.imageUrl);
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _openAnnouncementDetail(item),
                            borderRadius: BorderRadius.circular(14.r),
                            child: Ink(
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14.r),
                                boxShadow: SpecShadows.card,
                                border: item.pinned
                                    ? Border.all(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (item.pinned) ...[
                                        Icon(
                                          Icons.push_pin,
                                          size: 14.sp,
                                          color: AppColors.error,
                                        ),
                                        SizedBox(width: 4.w),
                                        _pill(
                                          'PINNED',
                                          AppColors.error.withValues(
                                            alpha: 0.12,
                                          ),
                                          AppColors.error,
                                        ),
                                      ],
                                      const Spacer(),
                                      Text(
                                        _formatDate(item.createdAt),
                                        style: AppTextStyles.bodyS.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item.title.isNotEmpty) ...[
                                    SizedBox(height: 8.h),
                                    Text(
                                      item.title,
                                      style: AppTextStyles.labelL.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                  if (resolvedImg.isNotEmpty) ...[
                                    SizedBox(height: 10.h),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10.r),
                                      child: Image.network(
                                        resolvedImg,
                                        width: double.infinity,
                                        height: 165.h,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                  ],
                                  if (item.content.isNotEmpty) ...[
                                    SizedBox(height: 8.h),
                                    Text(
                                      item.content,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodyS.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Posted by ${item.createdByName}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: AppColors.textLight,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
