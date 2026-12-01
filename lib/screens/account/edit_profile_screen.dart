import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loader_modal.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _gender = 'Male';
  bool _saving = false;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phone;
      _gender = user.gender == 'Female' ? 'Female' : 'Male';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    if (name.isEmpty) {
      AppToast.show(context, 'Should not be empty', type: AppToastType.info);
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      setState(() => _phoneError = 'Must be 10 digits');
      return;
    }
    setState(() {
      _phoneError = null;
      _saving = true;
    });
    try {
      await context.read<AuthProvider>().updateUserFields({
        'fullName': name,
        'phone': phone,
        'gender': _gender,
      });
      if (!mounted) return;
      AppToast.show(context, 'Details Updated', type: AppToastType.success);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Failed to update: $e', type: AppToastType.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      visible: _saving,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 23,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Full Name',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Full Name',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Gender',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold),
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
                              color: selected
                                  ? AppColors.primary
                                  : const Color(0xFFEAEAEA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              g,
                              style: TextStyle(
                                color:
                                    selected ? AppColors.white : AppColors.darkText,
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
                const Text(
                  'Phone Number',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: InputDecoration(
                    counterText: '',
                    border: const OutlineInputBorder(),
                    hintText: '10-digit Phone Number',
                    errorText: _phoneError,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _save,
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
