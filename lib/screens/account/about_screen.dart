import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../widgets/app_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/founders.jpg',
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              AppData.foundersTitle,
              style: TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 23,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              AppData.foundersSubtitle,
              style: TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 16.5,
                color: AppColors.accentBlue,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              AppData.foundersIntro,
              style: TextStyle(
                fontSize: 16.5,
                height: 1.55,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 16),
            ...AppData.foundersSections.map((sec) {
              final title = sec['title']!.first;
              final paragraphs = sec['paragraphs']!;
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18.5,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...paragraphs.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          p,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => launchUrl(
                  Uri.parse(AppData.hospitalWebsite),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text(
                  'Open Website ',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
