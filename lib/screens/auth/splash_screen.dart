import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _precacheCriticalAssets();
        _checkLogin();
      }
    });
  }

  Future<void> _precacheCriticalAssets() async {
    if (!mounted) return;
    const assets = [
      'assets/images/banner_colored.png',
      'assets/images/user.png',
      'assets/images/doctor.png',
      'assets/images/doctors.png',
      'assets/images/pills.png',
      'assets/images/mri.png',
      'assets/images/rx.png',
      'assets/images/surgery.png',
      'assets/images/ambulance.png',
      'assets/images/home.png',
      'assets/images/home_white.png',
      'assets/images/document.png',
      'assets/images/document_white.png',
      'assets/images/create.png',
      'assets/images/create_white.png',
      'assets/images/event_blue.png',
      'assets/images/event.png',
      'assets/images/user_blue.png',
      'assets/images/user_white.png',
    ];
    for (final path in assets) {
      if (!mounted) return;
      precacheImage(AssetImage(path), context).catchError((_) {});
    }
  }

  Future<void> _checkLogin() async {
    dynamic user;
    try {
      final auth = context.read<AuthProvider>();
      final userFuture = auth.loadFromStorage();
      await Future.wait<void>([
        userFuture,
        Future<void>.delayed(const Duration(milliseconds: 700)),
      ]);
      user = await userFuture;
    } catch (_) {}
    if (!mounted) return;
    if (user != null && (user.email as String).isNotEmpty) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.tabs);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.appIntro);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Image.asset(
          'assets/images/splash.png',
          width: 240,
          height: 240,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Image.asset(
            'assets/images/splashscreen_logo.png',
            width: 180,
            height: 180,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
