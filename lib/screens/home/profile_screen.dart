import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../models/user_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/custom_calendar_picker.dart';
import '../../widgets/loader_modal.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _medicalHistoryCtrl = TextEditingController();
  final _abhaCtrl = TextEditingController();

  String? _bloodGroup;
  DateTime _birthDate = DateTime(1998, 1, 1);
  bool _birthSelected = false;
  bool _saving = false;
  bool _editingMedical = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _bloodGroup = user.bloodGroup;
      _medicalHistoryCtrl.text = user.medicalHistory ?? '';
      _abhaCtrl.text = user.abha ?? '';
      if (user.birthDate != null && user.birthDate!.isNotEmpty) {
        final parsed = FirebaseService.parseFlexibleDate(user.birthDate);
        if (parsed != null) {
          _birthDate = parsed;
          _birthSelected = true;
        }
      }
    }
  }

  @override
  void dispose() {
    _medicalHistoryCtrl.dispose();
    _abhaCtrl.dispose();
    super.dispose();
  }

  int _calculateAge(String? raw) {
    final dt = FirebaseService.parseFlexibleDate(raw);
    if (dt == null) return 0;
    final now = DateTime.now();
    int age = now.year - dt.year;
    if (now.month < dt.month || (now.month == dt.month && now.day < dt.day)) {
      age--;
    }
    return age;
  }

  void _openDobPicker() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomCalendarPicker(
            selectedDate: _birthDate,
            minDate: DateTime(1920, 1, 1),
            maxDate: DateTime.now(),
            onDateSelected: (d) {
              setState(() {
                _birthDate = d;
                _birthSelected = true;
              });
              Navigator.of(ctx).pop();
            },
          ),
        ),
      ),
    );
  }

  Future<void> _submitMedicalProfile() async {
    if (_bloodGroup == null || _bloodGroup!.isEmpty) {
      AppToast.show(context, 'Please select Blood Group', type: AppToastType.info);
      return;
    }
    if (!_birthSelected) {
      AppToast.show(context, 'Please select Date of Birth', type: AppToastType.info);
      return;
    }
    final abha = _abhaCtrl.text.trim();
    if (abha.isNotEmpty && !RegExp(r'^\d{14}$').hasMatch(abha)) {
      AppToast.show(
        context,
        'ABHA Number must be 14 digits',
        type: AppToastType.info,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AuthProvider>().updateUserFields({
        'bloodGroup': _bloodGroup,
        'medicalHistory': _medicalHistoryCtrl.text.trim(),
        'abha': _abhaCtrl.text.trim(),
        'birthDate': _birthDate.toIso8601String(),
        'isCompleted': true,
      });
      if (mounted) {
        setState(() => _editingMedical = false);
        AppToast.show(context, 'Profile Completed', type: AppToastType.success);
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Update failed: $e', type: AppToastType.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final showCompletedView = user.isCompleted && !_editingMedical;

    return LoaderOverlay(
      visible: _saving,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(whiteBackground: true),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: showCompletedView
              ? _buildCompletedView(user)
              : _buildCompleteForm(user),
        ),
      ),
    );
  }

  Widget _buildCompletedView(UserModel user) {
    final age = _calculateAge(user.birthDate);
    final dobDt = FirebaseService.parseFlexibleDate(user.birthDate);
    final dobFormatted = dobDt != null
        ? DateFormat('dd-MM-yyyy').format(dobDt)
        : ((user.birthDate ?? '').isEmpty ? 'Not set' : user.birthDate!);
    final rawAbha = (user.abha ?? '').trim();
    final abhaDisplay =
        (rawAbha.isEmpty || rawAbha == '0') ? 'Not provided' : rawAbha;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Identity & Stats Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF0F4F8),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: ClipOval(
                  child: CachedImageBox(
                    imageUrl: user.dataset,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    fallbackAsset: 'assets/images/user.png',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.darkText,
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 23,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatItem(
                      icon: Icons.history,
                      value: age > 0 ? '$age Years' : '-',
                      label: 'Age',
                    ),
                  ),
                  Expanded(
                    child: _ProfileStatItem(
                      icon: Icons.child_care_outlined,
                      value: dobFormatted,
                      label: 'Date of Birth',
                    ),
                  ),
                  Expanded(
                    child: _ProfileStatItem(
                      icon: Icons.water_drop_outlined,
                      value: (user.bloodGroup ?? '').isEmpty
                          ? '-'
                          : user.bloodGroup!,
                      label: 'Blood Group',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Personal Details Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 22),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Personal Details',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 22,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 18),
              _DetailLine(
                icon: Icons.phone_outlined,
                label: 'Phone:',
                value: user.phone.isEmpty ? 'Not provided' : user.phone,
              ),
              const SizedBox(height: 14),
              _DetailLine(
                icon: Icons.email_outlined,
                label: 'Email:',
                value: user.email.isEmpty ? 'Not provided' : user.email,
              ),
              const SizedBox(height: 14),
              _DetailLine(
                icon: Icons.badge_outlined,
                label: 'ABHA Number:',
                value: abhaDisplay,
              ),
              const Divider(height: 30, color: Color(0xFFE5E7EB)),
              const Text(
                'Any Existing Medical Conditions / Chronic Diseases?',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 15.5,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                (user.medicalHistory ?? '').isEmpty
                    ? 'None'
                    : user.medicalHistory!,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.mutedSlate,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.editProfile),
                  child: const Text(
                    'Edit Details',
                    style: TextStyle(
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 16.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompleteForm(UserModel user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Complete Profile',
            style: TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Fill in your medical details to personalize consultations',
            style: TextStyle(color: AppColors.mutedSlate, fontSize: 15),
          ),
          const SizedBox(height: 18),
          const Text(
            'Blood Group *',
            style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: AppData.bloodGroups.contains(_bloodGroup) ? _bloodGroup : null,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            hint: const Text('Select Blood Group'),
            items: AppData.bloodGroups
                .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                .toList(),
            onChanged: (v) => setState(() => _bloodGroup = v),
          ),
          const SizedBox(height: 14),
          const Text(
            'Date of Birth *',
            style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _openDobPicker,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderGrey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _birthSelected
                        ? DateFormat('dd-MM-yyyy').format(_birthDate)
                        : 'Select Date of Birth',
                    style: TextStyle(
                      color: _birthSelected ? AppColors.darkText : AppColors.hintGrey,
                    ),
                  ),
                  const Icon(Icons.calendar_month, color: AppColors.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'ABHA Number',
            style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _abhaCtrl,
            keyboardType: TextInputType.number,
            maxLength: 14,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              counterText: '',
              hintText: '14-digit ABHA Number (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Medical History',
            style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _medicalHistoryCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Allergies, chronic conditions, past surgeries...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'To change Name, Phone or Gender visit Edit Profile.',
                  style: TextStyle(fontSize: 14, color: AppColors.mutedSlate),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.editProfile),
                child: const Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
              onPressed: _submitMedicalProfile,
              child: const Text(
                'Submit',
                style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _ProfileStatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 22, color: AppColors.darkText),
        const SizedBox(height: 6),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 15,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.mutedSlate,
          ),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.darkText),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: AppTheme.fontLatoRegular,
                fontSize: 15,
                color: AppColors.darkText,
              ),
              children: [
                TextSpan(
                  text: '$label  ',
                  style: const TextStyle(fontFamily: AppTheme.fontLatoBold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
