import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../navigation/app_router.dart';
import '../services/cart_provider.dart';

/// Header matching React Navigation `defaultHeaderOptions` and `toggledHeaderOptions`
/// from 07_Navigation.txt: height 96, banner_colored.png (157x57), Notices & Cart icon buttons.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final bool whiteBackground;
  final VoidCallback? onNoticesTap;
  final VoidCallback? onCartTap;

  const AppHeader({
    super.key,
    this.whiteBackground = false,
    this.onNoticesTap,
    this.onCartTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().totalCount;

    return Container(
      color: whiteBackground ? AppColors.white : AppColors.scaffoldBg,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 6,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/banner_colored.png',
            width: 157,
            height: 52,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Text(
              'Faith Hospital',
              style: TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 18,
                color: AppColors.primary,
              ),
            ),
          ),
          Row(
            children: [
              _HeaderIconButton(
                icon: Icons.notifications_none,
                onTap: onNoticesTap ??
                    () => Navigator.of(context).pushNamed(AppRoutes.notices),
              ),
              const SizedBox(width: 8),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _HeaderIconButton(
                    icon: Icons.shopping_cart_outlined,
                    onTap: onCartTap ??
                        () => Navigator.of(context).pushNamed(AppRoutes.cart),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 18),
                        child: Text(
                          '$cartCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 25,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
