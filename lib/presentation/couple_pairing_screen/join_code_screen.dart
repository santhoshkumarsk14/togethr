import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart';
import '../../core/services/auth_service.dart';
import 'widgets/join_code_card_widget.dart';
import 'widgets/success_celebration_widget.dart';

class CoupleJoinCodeScreen extends StatefulWidget {
  const CoupleJoinCodeScreen({super.key});

  @override
  State<CoupleJoinCodeScreen> createState() => _CoupleJoinCodeScreenState();
}

class _CoupleJoinCodeScreenState extends State<CoupleJoinCodeScreen> {
  bool _isJoiningCode = false;
  String? _joinErrorMessage;
  bool _isPairingSuccessful = false;
  String _partnerName = "Your Partner";

  Future<void> _joinWithCode(String code) async {
    setState(() {
      _isJoiningCode = true;
      _joinErrorMessage = null;
    });
    try {
      final userId = AuthService().currentUser?.uid;
      if (userId == null) throw Exception('Not logged in');
      final user = await AuthService().joinWithCode(code, userId);
      setState(() {
        _partnerName = user.partnerId ?? "Partner";
        _isJoiningCode = false;
        _isPairingSuccessful = true;
      });
    } catch (e) {
      setState(() {
        _isJoiningCode = false;
        _joinErrorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onContinueAfterSuccess() {
    Navigator.pushNamed(
      context,
      '/pairing-confirmation',
      arguments: {'partnerName': _partnerName},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join with Code'),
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
        child: _isPairingSuccessful
            ? SuccessCelebrationWidget(
                partnerName: _partnerName,
                onContinue: _onContinueAfterSuccess,
              )
            : Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: JoinCodeCardWidget(
                    onJoinCode: _joinWithCode,
                    isLoading: _isJoiningCode,
                    errorMessage: _joinErrorMessage,
                  ),
                ),
              ),
      ),
    );
  }
} 