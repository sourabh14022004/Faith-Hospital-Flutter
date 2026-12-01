import 'package:material_ui/material_ui.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loader_modal.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _firebase = FirebaseService();
  bool _loading = false;
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    setState(() {
      _emailError = email.isEmpty
          ? 'Should not be empty'
          : (!email.contains('@') ? 'Invalid Email' : null);
    });
    if (_emailError != null) return;

    setState(() => _loading = true);
    try {
      await _firebase.sendPasswordResetEmail(email);
      _emailController.clear();
      if (mounted) {
        AppToast.show(
          context,
          'Password reset link sent on email',
          type: AppToastType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        final msg = e.toString().contains('user-not-found')
            ? 'Incorrect Email ID / No Account Found'
            : (e.toString().contains('invalid-email')
                ? 'Invalid Email ID'
                : 'Failed to send password reset email');
        AppToast.show(context, msg, type: AppToastType.info);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      visible: _loading,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40, bottom: 24),
                child: Image.asset(
                  'assets/images/banner.png',
                  width: 400,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'Faith Hospital',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 28,
                      fontFamily: AppTheme.fontLatoBold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 32, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Reset Password',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 32,
                              fontFamily: AppTheme.fontLatoBold,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Password reset link will be sent to your registered email, kindly check Inbox / Spam folders',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 17,
                              fontFamily: AppTheme.fontLatoRegular,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Email ID',
                            hintStyle: TextStyle(color: AppColors.hintGrey),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.borderGrey),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                          ),
                        ),
                        if (_emailError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 4),
                            child: Text(
                              _emailError!,
                              style: const TextStyle(color: AppColors.crimson),
                            ),
                          ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _submit,
                            child: const Text(
                              'Send Reset Link',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Back to Login',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontFamily: AppTheme.fontLatoBold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
