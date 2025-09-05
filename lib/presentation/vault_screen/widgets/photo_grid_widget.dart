import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PhotoGridWidget extends StatelessWidget {
  final List<Map<String, dynamic>> photos;
  final Function(Map<String, dynamic>) onPhotoTap;
  final Function(Map<String, dynamic>) onPhotoLongPress;
  final bool isSelectionMode;
  final Set<String> selectedPhotos;

  const PhotoGridWidget({
    super.key,
    required this.photos,
    required this.onPhotoTap,
    required this.onPhotoLongPress,
    required this.isSelectionMode,
    required this.selectedPhotos,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2.w,
          mainAxisSpacing: 2.w,
          childAspectRatio: 1.0,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final photo = photos[index];
            final isSelected = selectedPhotos.contains(photo['id'].toString());

            return GestureDetector(
              onTap: () => onPhotoTap(photo),
              onLongPress: () => onPhotoLongPress(photo),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected
                      ? Border.all(color: AppTheme.primary, width: 3)
                      : null,
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomImageWidget(
                        imageUrl: photo['url'] as String,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (isSelectionMode)
                      Positioned(
                        top: 1.w,
                        right: 1.w,
                        child: Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.white.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.border,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? CustomIconWidget(
                                  iconName: 'check',
                                  color: Colors.white,
                                  size: 3.w,
                                )
                              : null,
                        ),
                      ),
                    if (photo['note'] != null &&
                        (photo['note'] as String).isNotEmpty)
                      Positioned(
                        bottom: 1.w,
                        left: 1.w,
                        child: Container(
                          padding: EdgeInsets.all(1.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: CustomIconWidget(
                            iconName: 'note',
                            color: Colors.white,
                            size: 3.w,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
          childCount: photos.length,
        ),
      ),
    );
  }
}
