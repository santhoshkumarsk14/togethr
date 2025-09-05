import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart';
import '../../core/services/auth_service.dart';
import 'widgets/create_code_card_widget.dart';

class CoupleCreateCodeScreen extends StatefulWidget {
  const CoupleCreateCodeScreen({super.key});

  @override
  State<CoupleCreateCodeScreen> createState() => _CoupleCreateCodeScreenState();
}

class _CoupleCreateCodeScreenState extends State<CoupleCreateCodeScreen> {
  String? _generatedCode;
  bool _isCreatingCode = false;
  Duration? _codeTimeRemaining;
  String? _errorMessage;

  Future<void> _createCoupleCode() async {
    setState(() {
      _isCreatingCode = true;
      _errorMessage = null;
    });
    try {
      final userId = AuthService().currentUser?.uid;
      if (userId == null) throw Exception('Not logged in');
      final code = await AuthService().createCoupleCode(userId);
      setState(() {
        _generatedCode = code;
        _isCreatingCode = false;
        _codeTimeRemaining = const Duration(hours: 24);
      });

      // Show success message and navigate back to main pairing screen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Couple code created: $code'),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 3),
          ),
        );

        // Navigate back to main pairing screen after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      setState(() {
        _isCreatingCode = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Couple Code'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ),
                CreateCodeCardWidget(
                  onCreateCode: _createCoupleCode,
                  generatedCode: _generatedCode,
                  isLoading: _isCreatingCode,
                  timeRemaining: _codeTimeRemaining,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 