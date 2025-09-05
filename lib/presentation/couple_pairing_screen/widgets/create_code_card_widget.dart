import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CreateCodeCardWidget extends StatefulWidget {
  final VoidCallback onCreateCode;
  final String? generatedCode;
  final bool isLoading;
  final Duration? timeRemaining;

  const CreateCodeCardWidget({
    super.key,
    required this.onCreateCode,
    this.generatedCode,
    this.isLoading = false,
    this.timeRemaining,
  });

  @override
  State<CreateCodeCardWidget> createState() => _CreateCodeCardWidgetState();
}

class _CreateCodeCardWidgetState extends State<CreateCodeCardWidget> {
  bool _isCodeCopied = false;

  void _copyToClipboard() {
    if (widget.generatedCode != null) {
      Clipboard.setData(ClipboardData(text: widget.generatedCode!));
      setState(() {
        _isCodeCopied = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Code copied to clipboard!'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Reset copied state after 3 seconds
      Future.delayed(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isCodeCopied = false;
          });
        }
      });
    }
  }

  void _shareCode() {
    if (widget.generatedCode != null) {
      // Using platform share functionality

      // For web, we'll copy to clipboard as sharing isn't available
      if (Theme.of(context).platform == TargetPlatform.android ||
          Theme.of(context).platform == TargetPlatform.iOS) {
        // In a real app, you would use share_plus package here
        _copyToClipboard();
      } else {
        _copyToClipboard();
      }
    }
  }

  String _formatTimeRemaining() {
    if (widget.timeRemaining == null) return '';

    final hours = widget.timeRemaining!.inHours;
    final minutes = widget.timeRemaining!.inMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m remaining';
    } else {
      return '${minutes}m remaining';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 15.w,
              height: 15.w,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'add_circle_outline',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 8.w,
                ),
              ),
            ),

            SizedBox(height: 16),

            // Title
            Text(
              'Create Couple Code',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 8),

            // Description
            Text(
              'Generate a unique code to share with your partner. They can use this code to connect with you.',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 24),

            // Generated Code Display or Create Button
            widget.generatedCode != null
                ? Column(
                    children: [
                      // Code Display
                      Container(
                        width: double.infinity,
                        padding:
                            EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppTheme
                              .lightTheme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              widget.generatedCode!,
                              style: AppTheme
                                  .lightTheme.textTheme.headlineMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (widget.timeRemaining != null) ...[
                              SizedBox(height: 8),
                              Text(
                                _formatTimeRemaining(),
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      SizedBox(height: 16),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _copyToClipboard,
                              icon: CustomIconWidget(
                                iconName:
                                    _isCodeCopied ? 'check' : 'content_copy',
                                color: _isCodeCopied
                                    ? AppTheme.lightTheme.colorScheme.tertiary
                                    : AppTheme.lightTheme.colorScheme.primary,
                                size: 18,
                              ),
                              label: Text(_isCodeCopied ? 'Copied!' : 'Copy'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _isCodeCopied
                                    ? AppTheme.lightTheme.colorScheme.tertiary
                                    : AppTheme.lightTheme.colorScheme.primary,
                                side: BorderSide(
                                  color: _isCodeCopied
                                      ? AppTheme.lightTheme.colorScheme.tertiary
                                      : AppTheme.lightTheme.colorScheme.outline,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _shareCode,
                              icon: CustomIconWidget(
                                iconName: 'share',
                                color: Colors.white,
                                size: 18,
                              ),
                              label: Text('Share'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.isLoading ? null : widget.onCreateCode,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: widget.isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text('Generate Code'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
