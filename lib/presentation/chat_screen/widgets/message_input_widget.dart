import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MessageInputWidget extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function(String) onSendVoiceMessage;
  final Function(String) onSendLoveSnap;
  final Function(String) onSendGif;
  final VoidCallback? onTypingStart;
  final VoidCallback? onTypingStop;

  const MessageInputWidget({
    super.key,
    required this.onSendMessage,
    required this.onSendVoiceMessage,
    required this.onSendLoveSnap,
    required this.onSendGif,
    this.onTypingStart,
    this.onTypingStop,
  });

  @override
  State<MessageInputWidget> createState() => _MessageInputWidgetState();
}

class _MessageInputWidgetState extends State<MessageInputWidget> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final AudioRecorder _audioRecorder = AudioRecorder();

  bool _isRecording = false;
  bool _showEmojiPicker = false;
  bool _isTyping = false;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
    _initializeCamera();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    _audioRecorder.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final isCurrentlyTyping = _textController.text.isNotEmpty;
    if (isCurrentlyTyping != _isTyping) {
      setState(() {
        _isTyping = isCurrentlyTyping;
      });
      if (isCurrentlyTyping) {
        widget.onTypingStart?.call();
      } else {
        widget.onTypingStop?.call();
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      if (!await _requestCameraPermission()) return;

      _cameras = await availableCameras();
      if (_cameras!.isEmpty) return;

      final camera = kIsWeb
          ? _cameras!.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras!.first)
          : _cameras!.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras!.first);

      _cameraController = CameraController(
          camera, kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high);

      await _cameraController!.initialize();
      await _applySettings();
    } catch (e) {
      // Silent fail - camera functionality will be disabled
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    return (await Permission.camera.request()).isGranted;
  }

  Future<void> _applySettings() async {
    if (_cameraController == null) return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
    } catch (e) {
      // Ignore unsupported focus mode
    }

    if (!kIsWeb) {
      try {
        await _cameraController!.setFlashMode(FlashMode.auto);
      } catch (e) {
        // Ignore unsupported flash mode
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final XFile photo = await _cameraController!.takePicture();
      widget.onSendLoveSnap(photo.path);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        setState(() {
          _isRecording = true;
        });

        if (kIsWeb) {
          await _audioRecorder.start(
              const RecordConfig(encoder: AudioEncoder.wav),
              path: 'recording.wav');
        } else {
          await _audioRecorder.start(const RecordConfig(), path: 'recording.wav');
        }
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });

      if (path != null) {
        widget.onSendVoiceMessage(path);
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      widget.onSendMessage(text);
      _textController.clear();
      widget.onTypingStop?.call();
    }
  }

  void _showCameraBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 80.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
        ),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 1.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            Expanded(
              child: _cameraController != null &&
                      _cameraController!.value.isInitialized
                  ? CameraPreview(_cameraController!)
                  : Center(
                      child: Text(
                        'Camera not available',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: CustomIconWidget(
                      iconName: 'close',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 6.w,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _capturePhoto();
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 0.5.w,
                        ),
                      ),
                      child: CustomIconWidget(
                        iconName: 'camera_alt',
                        color: Colors.white,
                        size: 8.w,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Switch camera functionality
                    },
                    icon: CustomIconWidget(
                      iconName: 'flip_camera_ios',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 6.w,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
    });
  }

  void _showGifPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 60.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
        ),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 1.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search GIFs...',
                  prefixIcon: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.all(2.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 2.w,
                  mainAxisSpacing: 2.w,
                  childAspectRatio: 1.2,
                ),
                itemCount: 10,
                itemBuilder: (context, index) {
                  final gifUrls = [
                    'https://media.giphy.com/media/3o7abKhOpu0NwenH3O/giphy.gif',
                    'https://media.giphy.com/media/l0MYt5jPR6QX5pnqM/giphy.gif',
                    'https://media.giphy.com/media/3o6Zt4HU9uwXmXSAuI/giphy.gif',
                    'https://media.giphy.com/media/l0HlvtIPzPdt2usKs/giphy.gif',
                    'https://media.giphy.com/media/3o7abAHdYvZdBNnGZq/giphy.gif',
                    'https://media.giphy.com/media/l0MYGb8Q5QXOwt3nW/giphy.gif',
                    'https://media.giphy.com/media/3o6ZtaO9BZHcOjmErm/giphy.gif',
                    'https://media.giphy.com/media/l0HlR2Q80bGAEXPy0/giphy.gif',
                    'https://media.giphy.com/media/3o7abBphHJngINCHio/giphy.gif',
                    'https://media.giphy.com/media/l0MYEqEzwMWFCg8rm/giphy.gif',
                  ];

                  return GestureDetector(
                    onTap: () {
                      widget.onSendGif(gifUrls[index % gifUrls.length]);
                      Navigator.pop(context);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2.w),
                      child: CustomImageWidget(
                        imageUrl: gifUrls[index % gifUrls.length],
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_showEmojiPicker)
          Container(
            height: 30.h,
            color: AppTheme.lightTheme.colorScheme.surface,
            child: GridView.builder(
              padding: EdgeInsets.all(4.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                crossAxisSpacing: 2.w,
                mainAxisSpacing: 2.w,
              ),
              itemCount: 64,
              itemBuilder: (context, index) {
                final emojis = [
                  '😀',
                  '😃',
                  '😄',
                  '😁',
                  '😆',
                  '😅',
                  '😂',
                  '🤣',
                  '😊',
                  '😇',
                  '🙂',
                  '🙃',
                  '😉',
                  '😌',
                  '😍',
                  '🥰',
                  '😘',
                  '😗',
                  '😙',
                  '😚',
                  '😋',
                  '😛',
                  '😝',
                  '😜',
                  '🤪',
                  '🤨',
                  '🧐',
                  '🤓',
                  '😎',
                  '🤩',
                  '🥳',
                  '😏',
                  '😒',
                  '😞',
                  '😔',
                  '😟',
                  '😕',
                  '🙁',
                  '☹️',
                  '😣',
                  '😖',
                  '😫',
                  '😩',
                  '🥺',
                  '😢',
                  '😭',
                  '😤',
                  '😠',
                  '😡',
                  '🤬',
                  '🤯',
                  '😳',
                  '🥵',
                  '🥶',
                  '😱',
                  '😨',
                  '😰',
                  '😥',
                  '😓',
                  '🤗',
                  '🤔',
                  '🤭',
                  '🤫',
                  '🤥',
                ];

                return GestureDetector(
                  onTap: () {
                    _textController.text += emojis[index % emojis.length];
                    _textController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _textController.text.length),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2.w),
                    ),
                    child: Center(
                      child: Text(
                        emojis[index % emojis.length],
                        style: TextStyle(fontSize: 6.w),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  onPressed: _toggleEmojiPicker,
                  icon: CustomIconWidget(
                    iconName: _showEmojiPicker ? 'keyboard' : 'emoji_emotions',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 6.w,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    maxLines: 4,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6.w),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor:
                          AppTheme.lightTheme.colorScheme.secondaryContainer,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 2.h,
                      ),
                    ),
                    onTap: () {
                      if (_showEmojiPicker) {
                        setState(() {
                          _showEmojiPicker = false;
                        });
                      }
                    },
                  ),
                ),
                IconButton(
                  onPressed: _showCameraBottomSheet,
                  icon: CustomIconWidget(
                    iconName: 'camera_alt',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 6.w,
                  ),
                ),
                IconButton(
                  onPressed: _showGifPicker,
                  icon: CustomIconWidget(
                    iconName: 'gif',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 6.w,
                  ),
                ),
                GestureDetector(
                  onLongPressStart: (_) => _startRecording(),
                  onLongPressEnd: (_) => _stopRecording(),
                  onTap: _textController.text.trim().isNotEmpty
                      ? _sendMessage
                      : null,
                  child: Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: _isRecording
                          ? AppTheme.lightTheme.colorScheme.error
                          : _textController.text.trim().isNotEmpty
                              ? AppTheme.lightTheme.primaryColor
                              : AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: CustomIconWidget(
                      iconName: _isRecording
                          ? 'stop'
                          : _textController.text.trim().isNotEmpty
                              ? 'send'
                              : 'mic',
                      color: Colors.white,
                      size: 5.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}