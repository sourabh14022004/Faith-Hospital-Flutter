import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String fontLatoRegular = 'Lato-Regular';
  static const String fontLatoBold = 'Lato-Bold';
  static const String fontPoppinsMedium = 'Poppins-Medium';

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: false,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      fontFamily: fontLatoRegular,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accentBlue,
        surface: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffoldBg,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: fontLatoBold,
          color: AppColors.darkText,
          fontSize: 26,
        ),
        titleMedium: TextStyle(
          fontFamily: fontLatoBold,
          color: AppColors.darkText,
          fontSize: 18,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontLatoRegular,
          color: AppColors.darkText,
          fontSize: 16,
        ),
      ),
    );
  }
}
