import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class JoinCodeCardWidget extends StatefulWidget {
  final Function(String) onJoinCode;
  final bool isLoading;
  final String? errorMessage;

  const JoinCodeCardWidget({
    super.key,
    required this.onJoinCode,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<JoinCodeCardWidget> createState() => _JoinCodeCardWidgetState();
}

class _JoinCodeCardWidgetState extends State<JoinCodeCardWidget> {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isCodeValid = false;

  @override
  void initState() {
    super.initState();
    _codeController.addListener(_validateCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _validateCode() {
    final code = _codeController.text.trim();
    final isValid = code.length == 6 && RegExp(r'^[A-Z0-9]{6}$').hasMatch(code);

    if (_isCodeValid != isValid) {
      setState(() {
        _isCodeValid = isValid;
      });
    }
  }

  void _onJoinPressed() {
    if (_isCodeValid && !widget.isLoading) {
      _focusNode.unfocus();
      widget.onJoinCode(_codeController.text.trim());
    }
  }

  void _onCodeChanged(String value) {
    // Auto-format to uppercase
    final formattedValue = value.toUpperCase();
    if (formattedValue != value) {
      _codeController.value = TextEditingValue(
        text: formattedValue,
        selection: TextSelection.collapsed(offset: formattedValue.length),
      );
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
                color: AppTheme.lightTheme.colorScheme.secondary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'login',
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  size: 8.w,
                ),
              ),
            ),

            SizedBox(height: 16),

            // Title
            Text(
              'Join with Code',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 8),

            // Description
            Text(
              'Enter the 6-digit code shared by your partner to connect your accounts together.',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 24),

            // Code Input Field
            TextField(
              controller: _codeController,
              focusNode: _focusNode,
              enabled: !widget.isLoading,
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 8,
              ),
              decoration: InputDecoration(
                hintText: 'ABC123',
                hintStyle:
                    AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  letterSpacing: 8,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.5),
                ),
                errorText: widget.errorMessage,
                errorMaxLines: 2,
                contentPadding:
                    EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.outline,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.outline,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.error,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.error,
                    width: 2,
                  ),
                ),
              ),
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              buildCounter: (context,
                  {required currentLength, required isFocused, maxLength}) {
                return Text(
                  '$currentLength/6',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                );
              },
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: _onCodeChanged,
              onSubmitted: (_) => _onJoinPressed(),
            ),

            SizedBox(height: 24),

            // Join Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _isCodeValid && !widget.isLoading ? _onJoinPressed : null,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _isCodeValid
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.3),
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
                    : Text('Join Partner'),
              ),
            ),

            SizedBox(height: 12),

            // Help Text
            TextButton(
              onPressed: widget.isLoading
                  ? null
                  : () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('How to Join'),
                          content: Text(
                            'Ask your partner to create a couple code and share it with you. '
                            'The code is 6 characters long and expires after 24 hours for security.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text('Got it'),
                            ),
                          ],
                        ),
                      );
                    },
              child: Text(
                'Need help?',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
