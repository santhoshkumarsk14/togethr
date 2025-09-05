import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CreateAlbumWidget extends StatefulWidget {
  final List<Map<String, dynamic>> availablePhotos;
  final Function(String, List<Map<String, dynamic>>) onCreateAlbum;

  const CreateAlbumWidget({
    super.key,
    required this.availablePhotos,
    required this.onCreateAlbum,
  });

  @override
  State<CreateAlbumWidget> createState() => _CreateAlbumWidgetState();
}

class _CreateAlbumWidgetState extends State<CreateAlbumWidget> {
  final TextEditingController _nameController = TextEditingController();
  final Set<String> _selectedPhotos = <String>{};

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.border,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                Text(
                  'Create Album',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: _selectedPhotos.isNotEmpty &&
                          _nameController.text.trim().isNotEmpty
                      ? _createAlbum
                      : null,
                  child: Text(
                    'Create',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: _selectedPhotos.isNotEmpty &&
                              _nameController.text.trim().isNotEmpty
                          ? AppTheme.primary
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(4.w),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Album Name',
                hintText: 'Enter album name',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'photo_album',
                    color: AppTheme.textSecondary,
                    size: 5.w,
                  ),
                ),
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Photos',
                  style: AppTheme.lightTheme.textTheme.titleSmall,
                ),
                Text(
                  '${_selectedPhotos.length} selected',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2.w,
                mainAxisSpacing: 2.w,
                childAspectRatio: 1.0,
              ),
              itemCount: widget.availablePhotos.length,
              itemBuilder: (context, index) {
                final photo = widget.availablePhotos[index];
                final photoId = photo['id'].toString();
                final isSelected = _selectedPhotos.contains(photoId);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      isSelected
                          ? _selectedPhotos.remove(photoId)
                          : _selectedPhotos.add(photoId);
                    });
                  },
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
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _createAlbum() {
    final selectedPhotosList = widget.availablePhotos
        .where((photo) => _selectedPhotos.contains(photo['id'].toString()))
        .toList();

    widget.onCreateAlbum(_nameController.text.trim(), selectedPhotosList);
    Navigator.pop(context);
  }
}
