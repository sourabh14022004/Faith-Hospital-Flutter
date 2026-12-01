import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';

class LoaderOverlay extends StatelessWidget {
  final bool visible;
  final Widget child;

  const LoaderOverlay({
    super.key,
    required this.visible,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (visible)
          Positioned.fill(
            child: Container(
              color: AppColors.primaryDark.withValues(alpha: 0.72),
              alignment: Alignment.center,
              child: Image.asset(
                'assets/images/loader.gif',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const CircularProgressIndicator(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
