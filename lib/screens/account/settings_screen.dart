import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isGuest = auth.isGuest;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: isGuest
                  ? Row(
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: ClipOval(
                            child: CachedImageBox(
                              imageUrl: AppData.defaultAvatarUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hello!',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 22,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                ),
                                onPressed: () async {
                                  await auth.logout();
                                  if (context.mounted) {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamedAndRemoveUntil(
                                      AppRoutes.login,
                                      (r) => false,
                                    );
                                  }
                                },
                                child: const Text('Login / Register'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: ClipOval(
                            child: CachedImageBox(
                              imageUrl: user?.dataset ?? AppData.defaultAvatarUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.fullName ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user?.email ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.mutedSlate,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgBlueTint,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.primary),
                                ),
                                child: Text(
                                  user?.type ?? 'Patient',
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 14,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 16),

            // Menu Options
            _MenuTile(
              icon: Icons.edit_outlined,
              title: 'Edit Profile',
              onTap: () {
                if (isGuest) {
                  LoginRequiredModal.show(
                    context,
                    message: 'Please login or register to edit your profile.',
                  );
                  return;
                }
                Navigator.of(context).pushNamed(AppRoutes.editProfile);
              },
            ),
            _MenuTile(
              icon: Icons.info_outline,
              title: 'About Founders',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            ),
            _MenuTile(
              icon: Icons.support_agent_outlined,
              title: 'Helpdesk / Support',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.helpdesk),
            ),
            _MenuTile(
              icon: Icons.share_outlined,
              title: 'Share the app',
              onTap: () => SharePlus.instance.share(
                ShareParams(text: AppData.shareMessage),
              ),
            ),
            if (!isGuest)
              _MenuTile(
                icon: Icons.logout,
                title: 'Logout',
                color: AppColors.red,
                onTap: () async {
                  await auth.logout();
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true)
                        .pushNamedAndRemoveUntil(
                      AppRoutes.appIntro,
                      (r) => false,
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 17,
            color: color == AppColors.red ? AppColors.red : AppColors.darkText,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.hintGrey),
        onTap: onTap,
      ),
    );
  }
}
