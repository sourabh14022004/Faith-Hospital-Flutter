import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/doctor_model.dart';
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

class CheckoutScreen extends StatefulWidget {
  final DoctorModel doctor;
  final int amountInPaise;

  const CheckoutScreen({
    super.key,
    required this.doctor,
    required this.amountInPaise,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _firebase = FirebaseService();
  final _razorpay = RazorpayService();

  late DateTime _bookingDate;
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
    final minDate = _minBookingDate;
    _bookingDate = minDate;
    final user = context.read<AuthProvider>().user;
    _patientName = user?.fullName ?? 'Guest User';
    _patientPhone = user?.phone ?? '';
    _patientGender = user?.gender ?? 'Male';
    _patientDOB = _formatDob(user?.birthDate) ?? '01-01-1998';
    _patientAbha = user?.abha ?? '';
    _patientMedicalHistory = user?.medicalHistory ?? '';
  }

  DateTime? _parseDate(dynamic v) {
    final dt = FirebaseService.parseFlexibleDate(v);
    if (dt == null) return null;
    return DateTime(dt.year, dt.month, dt.day);
  }

  DateTime get _minBookingDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final vFrom = _parseDate(widget.doctor.visitingFrom);
    if (vFrom != null && vFrom.isAfter(today)) return vFrom;
    return today;
  }

  DateTime get _maxBookingDate {
    final vTill = _parseDate(widget.doctor.visitingTill);
    if (vTill != null && !vTill.isBefore(_minBookingDate)) return vTill;
    return _minBookingDate.add(const Duration(days: 30));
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
                    hintText: 'Enter Phone Number',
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
                'Select Appointment Date',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              CustomCalendarPicker(
                selectedDate: _bookingDate,
                minDate: _minBookingDate,
                maxDate: _maxBookingDate,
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
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null || user.isGuest) {
      LoginRequiredModal.show(
        context,
        message: 'To book doctor appointment, please login or register.',
      );
      return;
    }

    setState(() => _processing = true);
    try {
      final paymentId = await _razorpay.openCheckout(
        amountInPaise: widget.amountInPaise,
        description: 'Appointment Fee',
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

      await _firebase.createDoctorAppointment(
        user: user,
        doctor: widget.doctor,
        patientName: _patientName,
        patientPhone: _patientPhone,
        patientGender: _patientGender,
        patientDOB: _patientDOB,
        bookingDate: FirebaseService.formatOrdinalDate(_bookingDate),
        paymentId: paymentId,
        amountInRupees: widget.amountInPaise / 100.0,
      );

      if (!mounted) return;
      AppToast.show(context, 'Appointment Confirmed', type: AppToastType.success);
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
    final doc = widget.doctor;

    return LoaderOverlay(
      visible: _processing,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Doctor Summary Card
              Container(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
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
                child: Column(
                  children: [
                    ClipOval(
                      child: CachedImageBox(
                        imageUrl: doc.photo,
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover,
                        fallbackAsset: 'assets/images/doctor.png',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      doc.fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 22,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.department,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _DoctorStatItem(
                            icon: Icons.work_outline,
                            title: doc.specialist.isEmpty
                                ? 'Specialist'
                                : doc.specialist,
                            subtitle: doc.role.isEmpty ? 'Doctor' : doc.role,
                          ),
                        ),
                        Expanded(
                          child: _DoctorStatItem(
                            icon: Icons.history,
                            title: FirebaseService.formatVisitingRange(
                                  doc.visitingFrom,
                                  doc.visitingTill,
                                ) ??
                                'Today',
                            subtitle: (doc.visitingFrom != null ||
                                    doc.visitingTill != null)
                                ? 'Visiting Dates'
                                : 'Last Active',
                          ),
                        ),
                        Expanded(
                          child: _DoctorStatItem(
                            icon: Icons.verified_outlined,
                            title:
                                doc.isAvailable ? 'Available' : 'Unavailable',
                            subtitle: 'Bookings',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              // Patient Details Card
              Container(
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
                    _PatientInfoRow(
                      icon: Icons.person_outline,
                      label: 'Name:',
                      value: _patientName,
                    ),
                    const SizedBox(height: 10),
                    _PatientInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone:',
                      value: _patientPhone,
                    ),
                    const SizedBox(height: 10),
                    _PatientInfoRow(
                      icon: Icons.transgender,
                      label: 'Gender:',
                      value: _patientGender,
                    ),
                    const SizedBox(height: 10),
                    _PatientInfoRow(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth:',
                      value: _patientDOB,
                    ),
                    const SizedBox(height: 10),
                    _PatientInfoRow(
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

class _DoctorStatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DoctorStatItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: AppColors.darkText),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 14,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.mutedSlate,
          ),
        ),
      ],
    );
  }
}

class _PatientInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PatientInfoRow({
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
