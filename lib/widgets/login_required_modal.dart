import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../navigation/app_router.dart';
import '../services/auth_provider.dart';

class LoginRequiredModal extends StatelessWidget {
  final String message;

  const LoginRequiredModal({
    super.key,
    this.message =
        'To Access Profile or Upload Prescriptions, you need to login or create an account',
  });

  static Future<void> show(
    BuildContext context, {
    String message =
        'To Access Profile or Upload Prescriptions, you need to login or create an account',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => LoginRequiredModal(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/login.png',
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.lock_outline,
                size: 72,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 17,
                height: 1.4,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  Navigator.of(context, rootNavigator: true).pop();
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true)
                        .pushNamedAndRemoveUntil(
                      AppRoutes.login,
                      (route) => false,
                    );
                  }
                },
                child: const Text(
                  'Login / Register',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 17,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoRegular,
                  color: AppColors.mutedSlate,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
