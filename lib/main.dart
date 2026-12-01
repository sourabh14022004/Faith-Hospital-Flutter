import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'navigation/app_router.dart';
import 'navigation/main_tabs_screen.dart';
import 'screens/auth/app_intro_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'services/auth_provider.dart';
import 'services/cart_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const FaithHospitalApp());
}

class FaithHospitalApp extends StatelessWidget {
  const FaithHospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (ctx) => CartProvider(ctx.read<AuthProvider>()),
          update: (_, auth, prev) => prev ?? CartProvider(auth),
        ),
        ChangeNotifierProvider(create: (_) => TabsController()),
      ],
      child: MaterialApp(
        title: 'Faith Hospital',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.appIntro: (_) => const AppIntroScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          AppRoutes.tabs: (_) => const MainTabsScreen(),
        },
      ),
    );
  }
}
