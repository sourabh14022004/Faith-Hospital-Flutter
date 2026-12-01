import 'dart:io';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/bottom_sheet_dropdown.dart';
import '../../widgets/custom_calendar_picker.dart';
import '../../widgets/loader_modal.dart';

class AddPrescriptionScreen extends StatefulWidget {
  const AddPrescriptionScreen({super.key});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _firebase = FirebaseService();
  final _remarksCtrl = TextEditingController();
  final _picker = ImagePicker();

  List<String> _doctors = [];
  String? _selectedDoctor;
  DateTime _selectedDate = DateTime.now();
  File? _imageFile;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final names = await _firebase.fetchDoctorNames();
      if (mounted) {
        setState(() {
          _doctors = [...names, 'Other'];
        });
      }
    } catch (_) {
      if (mounted) setState(() => _doctors = ['Other']);
    }
  }

  void _pickDate() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomCalendarPicker(
            selectedDate: _selectedDate,
            minDate: DateTime(2015, 1, 1),
            maxDate: DateTime.now().add(const Duration(days: 30)),
            onDateSelected: (d) {
              setState(() => _selectedDate = d);
              Navigator.of(ctx).pop();
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 70);
      if (picked != null && mounted) {
        setState(() => _imageFile = File(picked.path));
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      final denied = e.code.contains('denied') || e.code.contains('access');
      AppToast.show(
        context,
        denied
            ? 'Permission denied. Please allow camera/photo access in Settings.'
            : 'Unable to pick image: ${e.message ?? e.code}',
        type: AppToastType.info,
      );
    } catch (_) {
      if (mounted) {
        AppToast.show(
          context,
          'Unable to access camera or gallery.',
          type: AppToastType.info,
        );
      }
    }
  }

  Future<void> _submit() async {
    if (_selectedDoctor == null || _selectedDoctor!.isEmpty) {
      AppToast.show(context, 'Please select Doctor', type: AppToastType.info);
      return;
    }
    if (_imageFile == null) {
      AppToast.show(context, 'Please upload Prescription Image', type: AppToastType.info);
      return;
    }
    final uid = context.read<AuthProvider>().user?.userID ?? '';
    setState(() => _loading = true);
    try {
      await _firebase.addPrescription(
        userID: uid,
        doctorName: _selectedDoctor!,
        date: FirebaseService.formatOrdinalDate(_selectedDate),
        remarks: _remarksCtrl.text.trim(),
        imageFile: _imageFile!,
      );
      if (!mounted) return;
      AppToast.show(context, 'Prescription Uploaded', type: AppToastType.success);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Upload failed: $e', type: AppToastType.error);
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
                  'Upload Prescription',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select Doctor *',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                BottomSheetDropdown<String>(
                  value: _selectedDoctor,
                  hint: 'Choose Doctor',
                  sheetTitle: 'Select Doctor',
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: _doctors,
                  onChanged: (v) => setState(() => _selectedDoctor = v),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Prescription Date *',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDate,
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
                        Text(FirebaseService.formatOrdinalDate(_selectedDate)),
                        const Icon(Icons.calendar_today, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Prescription Image *',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                if (_imageFile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        _imageFile!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Description / Remarks',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _remarksCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Notes about medicines or follow-up...',
                    border: OutlineInputBorder(),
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
                    onPressed: _submit,
                    child: const Text(
                      'Upload Prescription',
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
