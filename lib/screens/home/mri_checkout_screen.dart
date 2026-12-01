import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/mri_test_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../services/razorpay_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/bottom_sheet_dropdown.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/custom_calendar_picker.dart';
import '../../widgets/loader_modal.dart';
import '../../widgets/login_required_modal.dart';

class MriCheckoutScreen extends StatefulWidget {
  final MriTestModel test;
  final int amountInPaise;

  const MriCheckoutScreen({
    super.key,
    required this.test,
    required this.amountInPaise,
  });

  @override
  State<MriCheckoutScreen> createState() => _MriCheckoutScreenState();
}

class _MriCheckoutScreenState extends State<MriCheckoutScreen> {
  final _firebase = FirebaseService();
  final _razorpay = RazorpayService();

  DateTime _bookingDate = DateTime.now();
  late String _patientName;
  late String _patientPhone;
  late String _patientGender;
  late String _patientDOB;
  late String _patientAbha;
  late String _patientMedicalHistory;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _patientName = user?.fullName ?? 'Guest User';
    _patientPhone = user?.phone ?? '';
    _patientGender = user?.gender ?? 'Male';
    _patientDOB = _formatDob(user?.birthDate) ?? '01-01-1998';
    _patientAbha = user?.abha ?? '';
    _patientMedicalHistory = user?.medicalHistory ?? '';
  }

  String? _formatDob(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('dd-MM-yyyy').format(dt);
  }

  void _openEditPatientModal() {
    final nameCtrl = TextEditingController(text: _patientName);
    final phoneCtrl = TextEditingController(text: _patientPhone);
    final abhaCtrl = TextEditingController(text: _patientAbha);
    final medicalCtrl = TextEditingController(text: _patientMedicalHistory);
    String gender = ['Male', 'Female', 'Other'].contains(_patientGender)
        ? _patientGender
        : 'Male';
    String dob = _patientDOB;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Patient Details',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Patient Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    counterText: '',
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                BottomSheetDropdown<String>(
                  value: gender,
                  hint: 'Select Gender',
                  sheetTitle: 'Select Gender',
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Male', 'Female', 'Other'],
                  onChanged: (v) {
                    if (v != null) setModalState(() => gender = v);
                  },
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    showDialog<void>(
                      context: ctx,
                      builder: (dCtx) => Dialog(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: CustomCalendarPicker(
                            selectedDate: DateTime(1998, 1, 1),
                            minDate: DateTime(1920, 1, 1),
                            maxDate: DateTime.now(),
                            onDateSelected: (dt) {
                              setModalState(
                                () => dob = DateFormat('dd-MM-yyyy').format(dt),
                              );
                              Navigator.of(dCtx).pop();
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(dob),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: abhaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ABHA Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: medicalCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Existing Medical Conditions',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _patientName = nameCtrl.text.trim();
                        _patientPhone = phoneCtrl.text.trim();
                        _patientGender = gender;
                        _patientDOB = dob;
                        _patientAbha = abhaCtrl.text.trim();
                        _patientMedicalHistory = medicalCtrl.text.trim();
                      });
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDatePickerModal() {
    final now = DateTime.now();
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Booking Date',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              CustomCalendarPicker(
                selectedDate: _bookingDate,
                minDate: now,
                maxDate: now.add(const Duration(days: 30)),
                onDateSelected: (d) {
                  setState(() => _bookingDate = d);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _payAndBook() async {
    final user = context.read<AuthProvider>().user;
    if (user == null || user.isGuest) {
      LoginRequiredModal.show(
        context,
        message: 'To book an MRI test, please login or register.',
      );
      return;
    }

    setState(() => _processing = true);
    try {
      final paymentId = await _razorpay.openCheckout(
        amountInPaise: widget.amountInPaise,
        description: 'MRI Test Booking Fee',
        contact: _patientPhone,
        email: user.email,
        prefillName: _patientName,
      );
      if (paymentId == null || paymentId.isEmpty) {
        throw Exception('Missing payment ID');
      }

      final capture = await _razorpay.capturePayment(
        paymentId: paymentId,
        amountInPaise: widget.amountInPaise,
      );
      if (!capture.captured) {
        throw Exception(capture.errorMessage ?? 'Capture failed');
      }

      await _firebase.createMriBooking(
        user: user,
        testId: widget.test.id,
        testName: widget.test.name,
        testCategory: widget.test.category,
        patientName: _patientName,
        patientPhone: _patientPhone,
        patientGender: _patientGender,
        patientDOB: _patientDOB,
        bookingDate: FirebaseService.formatOrdinalDate(_bookingDate),
        paymentId: paymentId,
        amountInRupees: widget.test.price,
      );

      if (!mounted) return;
      AppToast.show(context, 'MRI Test Booked Successfully', type: AppToastType.success);
      context.read<TabsController>().switchTab(1, ordersTab: 0);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Payment cancelled or failed: $e', type: AppToastType.info);
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final test = widget.test;
    final catStyle = test.categoryStyle;

    return LoaderOverlay(
      visible: _processing,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // MRI Summary Card matching 23_MRITests / 24_MRICheckout Styles
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSlate),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F5FF),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFDCE7FB)),
                          ),
                          alignment: Alignment.center,
                          child: CachedImageBox(
                            imageUrl: test.iconUrl,
                            width: 38,
                            height: 38,
                            fit: BoxFit.contain,
                            fallbackAsset: 'assets/images/mri.png',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: catStyle.bg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: catStyle.border),
                                ),
                                child: Text(
                                  test.category,
                                  style: TextStyle(
                                    color: catStyle.text,
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                test.name,
                                style: const TextStyle(
                                  color: AppColors.darkSlate,
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 20.5,
                                ),
                              ),
                              Text(
                                test.description,
                                style: const TextStyle(
                                  color: AppColors.mutedSlate,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(color: Color(0xFFF1F5F9), height: 1),
                    ),
                    const Row(
                      children: [
                        Expanded(
                          child: _HighlightTile(
                            icon: Icons.medical_services_outlined,
                            title: '1.5 Tesla',
                            sub: 'High Precision',
                          ),
                        ),
                        SizedBox(
                          width: 1,
                          height: 28,
                          child: ColoredBox(color: AppColors.borderSlate),
                        ),
                        Expanded(
                          child: _HighlightTile(
                            icon: Icons.schedule_outlined,
                            title: '24-48 Hrs',
                            sub: 'Fast Reports',
                          ),
                        ),
                        SizedBox(
                          width: 1,
                          height: 28,
                          child: ColoredBox(color: AppColors.borderSlate),
                        ),
                        Expanded(
                          child: _HighlightTile(
                            icon: Icons.verified_user_outlined,
                            title: 'Certified',
                            sub: 'Faith Lab',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSlate,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSlate),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TOTAL TEST FEE',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontFamily: AppTheme.fontLatoBold,
                                  color: AppColors.mutedSlate,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                '₹${test.price}',
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontFamily: AppTheme.fontLatoBold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldGreenBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.emeraldGreenBorder,
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.flash_on,
                                    size: 14, color: AppColors.emeraldGreen),
                                SizedBox(width: 4),
                                Text(
                                  'Instant Confirmation',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontFamily: AppTheme.fontLatoBold,
                                    color: AppColors.emeraldGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSlate),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Patient Details',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 20,
                                  color: AppColors.darkText,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'View & edit your personal details',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _openEditPatientModal,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF4FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 13.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MriPatientInfoRow(
                      icon: Icons.person_outline,
                      label: 'Name:',
                      value: _patientName,
                    ),
                    const SizedBox(height: 10),
                    _MriPatientInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone:',
                      value: _patientPhone,
                    ),
                    const SizedBox(height: 10),
                    _MriPatientInfoRow(
                      icon: Icons.transgender,
                      label: 'Gender:',
                      value: _patientGender,
                    ),
                    const SizedBox(height: 10),
                    _MriPatientInfoRow(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth:',
                      value: _patientDOB,
                    ),
                    const SizedBox(height: 10),
                    _MriPatientInfoRow(
                      icon: Icons.badge_outlined,
                      label: 'ABHA Number:',
                      value: _patientAbha,
                    ),
                    const Divider(height: 28, color: AppColors.borderLight),
                    const Text(
                      'Any Existing Medical Conditions / Chronic Diseases?',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 14.5,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _patientMedicalHistory.isEmpty
                          ? 'Nope'
                          : _patientMedicalHistory,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 18),
                    InkWell(
                      onTap: _openDatePickerModal,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Booking Date:  ${FirebaseService.formatOrdinalDate(_bookingDate)}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 14.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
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
                  onPressed: _payAndBook,
                  child: const Text(
                    'Pay & Confirm Booking',
                    style: TextStyle(
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;

  const _HighlightTile({
    required this.icon,
    required this.title,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFFF0F4FF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: AppColors.primary),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1E293B),
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 15,
          ),
        ),
        Text(
          sub,
          style: const TextStyle(
            color: AppColors.lightSlate,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}

class _MriPatientInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MriPatientInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.darkText),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 14.5,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 14.5,
              color: AppColors.darkText,
            ),
          ),
        ),
      ],
    );
  }
}
