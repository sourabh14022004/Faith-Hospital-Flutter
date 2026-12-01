import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';
import '../core/app_data.dart';
import '../core/app_theme.dart';
import '../models/user_model.dart';
import 'cached_image_box.dart';

/// User greeting banner matching the Faith Hospital APK Home header:
/// "Hey, `<name>` 👋" + "Welcome back" on the left, 48x48 circular avatar with #002266 border on the right.
class UserGreetingBanner extends StatelessWidget {
  final UserModel? user;
  final String subtitle;
  final VoidCallback? onAvatarTap;

  const UserGreetingBanner({
    super.key,
    required this.user,
    this.subtitle = 'Welcome back',
    this.onAvatarTap,
  });

  String _displayName() {
    final raw = (user?.fullName ?? '').trim();
    if (raw.isEmpty) return 'User';
    if (raw.length > 20) return '${raw.substring(0, 20)}...';
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = (user?.dataset ?? '').trim().isNotEmpty
        ? user!.dataset
        : AppData.defaultAvatarUrl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Hey, ',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF666666),
                          fontFamily: AppTheme.fontLatoRegular,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          _displayName(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF333333),
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.waving_hand,
                        size: 16,
                        color: Color(0xFFE0A000),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 28,
                      color: AppColors.primary,
                      fontFamily: AppTheme.fontLatoBold,
                      height: 1.23,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: onAvatarTap,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF0F4F8),
                border: Border.all(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: CachedImageBox(
                  imageUrl: avatarUrl,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  fallbackAsset: 'assets/images/user.png',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
