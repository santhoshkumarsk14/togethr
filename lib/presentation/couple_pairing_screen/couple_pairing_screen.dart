import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/auth_service.dart';
import './widgets/success_celebration_widget.dart';

class CouplePairingScreen extends StatefulWidget {
  const CouplePairingScreen({super.key});

  @override
  State<CouplePairingScreen> createState() => _CouplePairingScreenState();
}

class _CouplePairingScreenState extends State<CouplePairingScreen> {
  bool _isCreatingCode = false;
  bool _isJoiningCode = false;
  String? _joinErrorMessage;
  bool _isPairingSuccessful = false;
  String _partnerName = "Your Partner";

  Future<void> _createCoupleCode() async {
    setState(() {
      _isCreatingCode = true;
      _joinErrorMessage = null;
    });
    try {
      final userId = AuthService().currentUser?.uid;
      if (userId == null) throw Exception('Not logged in');
      final code = await AuthService().createCoupleCode(userId);
      setState(() {
        _isCreatingCode = false;
      });
      // Show the code to the user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Your couple code: $code')),
        );
      }
    } catch (e) {
      setState(() {
        _isCreatingCode = false;
        _joinErrorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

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
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Connect with Partner'),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pair with your partner',
                style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isCreatingCode ? null : _createCoupleCode,
                child: _isCreatingCode
                    ? const CircularProgressIndicator()
                    : const Text('Create Couple Code'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isJoiningCode
                    ? null
                    : () async {
                        final code = await showDialog<String>(
                          context: context,
                          builder: (context) {
                            final controller = TextEditingController();
                            return AlertDialog(
                              title: const Text('Enter Couple Code'),
                              content: TextField(
                                controller: controller,
                                decoration: const InputDecoration(hintText: 'ABC123'),
                                maxLength: 6,
                                textCapitalization: TextCapitalization.characters,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, controller.text.trim().toUpperCase()),
                                  child: const Text('Join'),
                                ),
                              ],
                            );
                          },
                        );
                        if (code != null && code.length == 6) {
                          _joinWithCode(code);
                        }
                      },
                child: _isJoiningCode
                    ? const CircularProgressIndicator()
                    : const Text('Join with Code'),
              ),
              if (_joinErrorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_joinErrorMessage!, style: const TextStyle(color: Colors.red)),
                ),
              if (_isPairingSuccessful)
                SuccessCelebrationWidget(
                  partnerName: _partnerName,
                  onContinue: _onContinueAfterSuccess,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
