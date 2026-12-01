import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';

enum AppToastType { info, success, error }

class AppToast {
  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();

    Color bg;
    Color border;
    Color textColor;
    switch (type) {
      case AppToastType.success:
        bg = AppColors.emeraldBg;
        border = AppColors.emerald;
        textColor = AppColors.emerald;
        break;
      case AppToastType.error:
        bg = AppColors.redBg;
        border = AppColors.red;
        textColor = AppColors.red;
        break;
      case AppToastType.info:
        bg = AppColors.amberBg;
        border = AppColors.amber;
        textColor = AppColors.amber;
        break;
    }

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 17,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
