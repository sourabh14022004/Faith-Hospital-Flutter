import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/bottom_sheet_dropdown.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/custom_calendar_picker.dart';
import '../../widgets/loader_modal.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _abhaCtrl = TextEditingController();
  final _medicalHistoryCtrl = TextEditingController();

  String _gender = 'Male';
  String? _bloodGroup;
  DateTime _birthDate = DateTime(1998, 1, 1);
  bool _birthSelected = false;
  bool _saving = false;
  String? _phoneError;
  String? _abhaError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phone;
      _emailCtrl.text = user.email;
      _gender = user.gender == 'Female' ? 'Female' : 'Male';
      _bloodGroup =
          AppData.bloodGroups.contains(user.bloodGroup) ? user.bloodGroup : null;
      final rawAbha = (user.abha ?? '').trim();
      _abhaCtrl.text = rawAbha == '0' ? '' : rawAbha;
      _medicalHistoryCtrl.text = user.medicalHistory ?? '';
      final parsedDob = FirebaseService.parseFlexibleDate(user.birthDate);
      if (parsedDob != null) {
        _birthDate = parsedDob;
        _birthSelected = true;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _abhaCtrl.dispose();
    _medicalHistoryCtrl.dispose();
    super.dispose();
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
    final abha = _abhaCtrl.text.trim();
    if (abha.isNotEmpty && !RegExp(r'^\d{14}$').hasMatch(abha)) {
      setState(() {
        _phoneError = null;
        _abhaError = 'ABHA Number must be 14 digits';
      });
      return;
    }
    setState(() {
      _phoneError = null;
      _abhaError = null;
      _saving = true;
    });
    try {
      final updates = <String, dynamic>{
        'fullName': name,
        'phone': phone,
        'gender': _gender,
        'abha': _abhaCtrl.text.trim(),
        'medicalHistory': _medicalHistoryCtrl.text.trim(),
        if (_bloodGroup != null) 'bloodGroup': _bloodGroup,
        if (_birthSelected)
          'birthDate': FirebaseService.formatOrdinalDate(_birthDate),
        if (_bloodGroup != null && _birthSelected) 'isCompleted': true,
      };
      await context.read<AuthProvider>().updateUserFields(updates);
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

  InputDecoration _fieldDecoration({
    required String hint,
    IconData? icon,
    String? errorText,
    bool readOnly = false,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      prefixIcon: icon != null
          ? Icon(icon, size: 20, color: AppColors.primary)
          : null,
      filled: true,
      fillColor: readOnly ? const Color(0xFFF3F5F8) : const Color(0xFFFAFBFD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderSlate),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderSlate),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return LoaderOverlay(
      visible: _saving,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Identity & Photo Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: ClipOval(
                        child: CachedImageBox(
                          imageUrl: user?.dataset ?? AppData.defaultAvatarUrl,
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                          fallbackAsset: 'assets/images/user.png',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameCtrl.text.isNotEmpty
                                ? _nameCtrl.text
                                : (user?.fullName ?? 'User'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 21,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _emailCtrl.text.isNotEmpty
                                ? _emailCtrl.text
                                : (user?.email ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.mutedSlate,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (_bloodGroup != null && _bloodGroup!.isNotEmpty)
                                _BadgeChip(
                                  icon: Icons.bloodtype_outlined,
                                  label: _bloodGroup!,
                                ),
                              if (user != null && user.dateCreated.isNotEmpty)
                                _BadgeChip(
                                  icon: Icons.event_available_outlined,
                                  label: 'Joined ${user.dateCreated}',
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Personal Details Card
              Container(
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
                      'Personal Information',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Full Name'),
                    TextField(
                      controller: _nameCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: _fieldDecoration(
                        hint: 'Full Name',
                        icon: Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Email'),
                    TextField(
                      controller: _emailCtrl,
                      readOnly: true,
                      decoration: _fieldDecoration(
                        hint: 'Email Address',
                        icon: Icons.email_outlined,
                        readOnly: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Gender'),
                    Row(
                      children: ['Male', 'Female'].map((g) {
                        final selected = _gender == g;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: g == 'Male' ? 10 : 0),
                            child: InkWell(
                              onTap: () => setState(() => _gender = g),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                      : const Color(0xFFF0F2F5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  g,
                                  style: TextStyle(
                                    color: selected
                                        ? AppColors.white
                                        : AppColors.darkText,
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
                    const _FieldLabel('Phone Number'),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: _fieldDecoration(
                        hint: '10-digit Phone Number',
                        icon: Icons.phone_outlined,
                        errorText: _phoneError,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Date of Birth'),
                    InkWell(
                      onTap: _openDobPicker,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFBFD),
                          border: Border.all(color: AppColors.borderSlate),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cake_outlined,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _birthSelected
                                    ? FirebaseService.formatOrdinalDate(_birthDate)
                                    : 'Select Date of Birth',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  color: _birthSelected
                                      ? AppColors.darkText
                                      : AppColors.hintGrey,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Health & Medical Details Card
              Container(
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
                      'Medical Details',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Blood Group'),
                    BottomSheetDropdown<String>(
                      value: _bloodGroup,
                      hint: 'Select Blood Group',
                      sheetTitle: 'Select Blood Group',
                      decoration: _fieldDecoration(
                        hint: 'Select Blood Group',
                        icon: Icons.bloodtype_outlined,
                      ),
                      items: AppData.bloodGroups,
                      onChanged: (v) => setState(() => _bloodGroup = v),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('ABHA Number'),
                    TextField(
                      controller: _abhaCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 14,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _fieldDecoration(
                        hint: 'Enter 14-digit ABHA Number (optional)',
                        icon: Icons.badge_outlined,
                        errorText: _abhaError,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Medical History / Chronic Conditions'),
                    TextField(
                      controller: _medicalHistoryCtrl,
                      maxLines: 3,
                      decoration: _fieldDecoration(
                        hint: 'Any allergies, chronic conditions, etc.',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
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
                  onPressed: _save,
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppTheme.fontLatoBold,
          fontSize: 14,
          color: AppColors.darkText,
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BadgeChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgBlueTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderSlate),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 11.5,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
