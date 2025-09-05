import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MessageBubbleWidget extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isMe;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isMe,
    this.onLongPress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final messageType = message['type'] as String? ?? 'text';

    return GestureDetector(
      onLongPress: onLongPress,
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              CircleAvatar(
                radius: 4.w,
                backgroundImage: NetworkImage(message['avatar'] ?? ''),
              ),
              SizedBox(width: 2.w),
            ],
            Flexible(
              child: Container(
                constraints: BoxConstraints(maxWidth: 70.w),
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppTheme.lightTheme.primaryColor
                      : AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4.w),
                    topRight: Radius.circular(4.w),
                    bottomLeft: Radius.circular(isMe ? 4.w : 1.w),
                    bottomRight: Radius.circular(isMe ? 1.w : 4.w),
                  ),
                  border: !isMe
                      ? Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          width: 1,
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMessageContent(messageType),
                    SizedBox(height: 1.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(message['timestamp']),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: isMe
                                ? Colors.white.withValues(alpha: 0.7)
                                : AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (isMe) ...[
                          SizedBox(width: 1.w),
                          _buildDeliveryStatus(),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isMe) ...[
              SizedBox(width: 2.w),
              CircleAvatar(
                radius: 4.w,
                backgroundImage: NetworkImage(message['myAvatar'] ?? ''),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(String messageType) {
    switch (messageType) {
      case 'love_snap':
        return _buildLoveSnapContent();
      case 'voice':
        return _buildVoiceContent();
      case 'gif':
        return _buildGifContent();
      default:
        return _buildTextContent();
    }
  }

  Widget _buildTextContent() {
    return Text(
      message['content'] ?? '',
      style: TextStyle(
        fontSize: 14.sp,
        color: isMe ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildLoveSnapContent() {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3.w),
        color: Colors.black.withValues(alpha: 0.1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3.w),
            child: CustomImageWidget(
              imageUrl: message['imageUrl'] ?? '',
              width: 40.w,
              height: 40.w,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: 'play_arrow',
              color: Colors.white,
              size: 6.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceContent() {
    final duration = message['duration'] ?? '0:00';
    return Container(
      width: 50.w,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: isMe
                  ? Colors.white.withValues(alpha: 0.2)
                  : AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: 'play_arrow',
              color: isMe ? Colors.white : AppTheme.lightTheme.primaryColor,
              size: 4.w,
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Container(
              height: 1.h,
              decoration: BoxDecoration(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.3)
                    : AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.4,
                child: Container(
                  decoration: BoxDecoration(
                    color:
                        isMe ? Colors.white : AppTheme.lightTheme.primaryColor,
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            duration,
            style: TextStyle(
              fontSize: 10.sp,
              color: isMe
                  ? Colors.white.withValues(alpha: 0.8)
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGifContent() {
    return Container(
      width: 35.w,
      height: 25.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.w),
        child: CustomImageWidget(
          imageUrl: message['gifUrl'] ?? '',
          width: 35.w,
          height: 25.w,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildDeliveryStatus() {
    final status = message['status'] ?? 'sent';
    Color iconColor = Colors.white.withValues(alpha: 0.7);

    switch (status) {
      case 'delivered':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'done',
              color: iconColor,
              size: 3.w,
            ),
            Transform.translate(
              offset: Offset(-1.w, 0),
              child: CustomIconWidget(
                iconName: 'done',
                color: iconColor,
                size: 3.w,
              ),
            ),
          ],
        );
      case 'read':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'done',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              size: 3.w,
            ),
            Transform.translate(
              offset: Offset(-1.w, 0),
              child: CustomIconWidget(
                iconName: 'done',
                color: AppTheme.lightTheme.colorScheme.tertiary,
                size: 3.w,
              ),
            ),
          ],
        );
      default:
        return CustomIconWidget(
          iconName: 'done',
          color: iconColor,
          size: 3.w,
        );
    }
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';

    DateTime dateTime;
    if (timestamp is DateTime) {
      dateTime = timestamp;
    } else if (timestamp is String) {
      dateTime = DateTime.tryParse(timestamp) ?? DateTime.now();
    } else {
      return '';
    }

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${dateTime.month}/${dateTime.day}';
    } else {
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : hour;
      return '${displayHour}:${dateTime.minute.toString().padLeft(2, '0')} $period';
    }
  }
}
