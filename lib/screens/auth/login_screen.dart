import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loader_modal.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _emailError = email.isEmpty
          ? 'Should not be empty'
          : (!email.contains('@') ? 'Invalid Email' : null);
      _passwordError = password.isEmpty
          ? 'Should not be empty'
          : (password.length < 6 ? 'Invalid Password' : null);
    });

    if (_emailError != null || _passwordError != null) return;

    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().login(email, password);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.tabs,
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        AppToast.show(
          context,
          'Incorrect Email/Password',
          type: AppToastType.info,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _skipLogin() async {
    await context.read<AuthProvider>().loginAsGuest();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.tabs,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      visible: _loading,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40, bottom: 24),
                child: Image.asset(
                  'assets/images/banner.png',
                  width: 220,
                  height: 80,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'Faith Hospital',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 28,
                      fontFamily: AppTheme.fontLatoBold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 32, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Login',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 34,
                              fontFamily: AppTheme.fontLatoBold,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Email ID',
                            hintStyle: TextStyle(color: AppColors.hintGrey),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.borderGrey),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                          ),
                        ),
                        if (_emailError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 4),
                            child: Text(
                              _emailError!,
                              style: const TextStyle(
                                color: AppColors.crimson,
                                fontFamily: AppTheme.fontLatoRegular,
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _handleLogin(),
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: const TextStyle(color: AppColors.hintGrey),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.hintGrey,
                              ),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.borderGrey),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        if (_passwordError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 4),
                            child: Text(
                              _passwordError!,
                              style: const TextStyle(
                                color: AppColors.crimson,
                                fontFamily: AppTheme.fontLatoRegular,
                              ),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.forgotPassword),
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: AppColors.darkText,
                                fontSize: 17,
                                fontFamily: AppTheme.fontLatoBold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _handleLogin,
                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Don't have an account? ",
                                style: TextStyle(
                                  fontFamily: AppTheme.fontLatoRegular,
                                  color: AppColors.darkText,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.register),
                                child: const Text(
                                  'Register',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontFamily: AppTheme.fontLatoBold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: _skipLogin,
                            child: const Text(
                              'or Skip Login',
                              style: TextStyle(
                                color: AppColors.linkBlue,
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
