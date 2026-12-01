import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loader_modal.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _picker = ImagePicker();

  String _gender = 'Male';
  bool _obscurePassword = true;
  bool _loading = false;
  File? _photoFile;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _phoneError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 35,
      );
      if (picked != null) {
        setState(() => _photoFile = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Unable to select photo: $e', type: AppToastType.info);
      }
    }
  }

  void _showPhotoPickerModal() {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkWell(
                onTap: () => _pickImage(ImageSource.camera),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/camera.png', width: 48, height: 48),
                    const SizedBox(height: 8),
                    const Text(
                      'Camera',
                      style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 17),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _pickImage(ImageSource.gallery),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/picture.png', width: 48, height: 48),
                    const SizedBox(height: 8),
                    const Text(
                      'Gallery',
                      style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 17),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final phone = _phoneController.text.trim();

    setState(() {
      _nameError = name.isEmpty ? 'Should not be empty' : null;
      _emailError = email.isEmpty
          ? 'Must not be empty'
          : (!email.contains('@') ? 'Invalid Email' : null);
      _passwordError = password.length < 6 ? 'Must be 6 or more characters' : null;
      _phoneError = !RegExp(r'^\d{10}$').hasMatch(phone)
          ? 'Must be 10 digits'
          : null;
    });

    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _phoneError != null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().register(
            fullName: name,
            email: email,
            password: password,
            phone: phone,
            gender: _gender,
            passportFile: _photoFile,
          );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.tabs,
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        final msg = e.toString().contains('email-already-in-use')
            ? 'Email ID already in use'
            : 'Registration failed: $e';
        AppToast.show(context, msg, type: AppToastType.info);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Image.asset(
                  'assets/images/banner.png',
                  width: 190,
                  height: 60,
                  fit: BoxFit.contain,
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
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create Account',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 30,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Make sure you have access to the entered Email ID / Phone Number.',
                          style: TextStyle(
                            color: AppColors.mutedSlate,
                            fontSize: 16,
                            fontFamily: AppTheme.fontLatoRegular,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: InkWell(
                            onTap: _showPhotoPickerModal,
                            borderRadius: BorderRadius.circular(55),
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: const Color(0xFFE3E3E3),
                                  backgroundImage: _photoFile != null
                                      ? FileImage(_photoFile!)
                                      : const NetworkImage(AppData.defaultAvatarUrl)
                                          as ImageProvider,
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildInput(
                          controller: _nameController,
                          hint: 'Name',
                          error: _nameError,
                          action: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Gender',
                          style: TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 15,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: ['Male', 'Female'].map((g) {
                            final selected = _gender == g;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: g == 'Male' ? 10 : 0),
                                child: InkWell(
                                  onTap: () => setState(() => _gender = g),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected ? AppColors.primary : const Color(0xFFEAEAEA),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      g,
                                      style: TextStyle(
                                        color: selected ? AppColors.white : AppColors.darkText,
                                        fontFamily: AppTheme.fontLatoBold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        _buildInput(
                          controller: _emailController,
                          hint: 'Email',
                          error: _emailError,
                          keyboardType: TextInputType.emailAddress,
                          action: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            color: AppColors.darkText,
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
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: AppColors.hintGrey,
                              ),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.borderGrey),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                          ),
                        ),
                        if (_passwordError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _passwordError!,
                              style: const TextStyle(color: Colors.red, fontSize: 14),
                            ),
                          ),
                        const SizedBox(height: 14),
                        _buildInput(
                          controller: _phoneController,
                          hint: 'Phone',
                          error: _phoneError,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: const TextSpan(
                              style: TextStyle(
                                color: AppColors.mutedSlate,
                                fontSize: 14,
                                fontFamily: AppTheme.fontLatoRegular,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Terms & Privacy Policy',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontFamily: AppTheme.fontLatoBold,
                                  ),
                                ),
                                TextSpan(text: ' of Faith Hospital, Nagaland'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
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
                            onPressed: _handleRegister,
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: TextButton(
                            onPressed: () =>
                                Navigator.of(context).pushReplacementNamed(AppRoutes.login),
                            child: const Text(
                              'Already have an account? Login',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontFamily: AppTheme.fontLatoBold,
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

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    String? error,
    TextInputType? keyboardType,
    TextInputAction? action,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: action,
          maxLength: maxLength,
          style: const TextStyle(
            color: AppColors.darkText,
            fontFamily: AppTheme.fontLatoBold,
          ),
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            hintStyle: const TextStyle(color: AppColors.hintGrey),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.borderGrey),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
      ],
    );
  }
}
