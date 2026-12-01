import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/doctor_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';
import '../../widgets/pinned_header_delegate.dart';
import '../../widgets/user_greeting_banner.dart';

class VisitingConsultantsScreen extends StatefulWidget {
  const VisitingConsultantsScreen({super.key});

  @override
  State<VisitingConsultantsScreen> createState() =>
      _VisitingConsultantsScreenState();
}

class _VisitingConsultantsScreenState extends State<VisitingConsultantsScreen> {
  final _firebase = FirebaseService();
  final _searchCtrl = TextEditingController();
  List<DoctorModel> _consultants = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  DateTime? _parseDate(dynamic v) => FirebaseService.parseFlexibleDate(v);

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isPastVisit(DoctorModel doc) {
    final till = _parseDate(doc.visitingTill);
    if (till == null) return !doc.isAvailable;
    final today = _dateOnly(DateTime.now());
    return today.isAfter(_dateOnly(till));
  }

  bool _isUpcomingVisit(DoctorModel doc) {
    final from = _parseDate(doc.visitingFrom);
    if (from == null) return false;
    final today = _dateOnly(DateTime.now());
    return today.isBefore(_dateOnly(from));
  }

  bool _isUnavailable(DoctorModel doc) {
    return !doc.isActive || _isPastVisit(doc) || _isUpcomingVisit(doc);
  }

  String _formatVisitingDate(DoctorModel doc) {
    return FirebaseService.formatVisitingRange(
          doc.visitingFrom,
          doc.visitingTill,
        ) ??
        'Schedule available on booking';
  }

  Future<void> _load({bool forceRefresh = false}) async {
    setState(() => _loading = true);
    try {
      final list = await _firebase.fetchVisitingConsultants(
        forceRefresh: forceRefresh,
      );
      list.sort((a, b) {
        final pa = _isPastVisit(a) ? 1 : 0;
        final pb = _isPastVisit(b) ? 1 : 0;
        return pa.compareTo(pb);
      });
      if (mounted) setState(() => _consultants = list);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  String _capitalizeFirst(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _consultants.where((c) {
      if (q.isEmpty) return true;
      return c.fullName.toLowerCase().contains(q) ||
          c.department.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(whiteBackground: true),
      body: RefreshIndicator(
        onRefresh: () => _load(forceRefresh: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.white,
                child: UserGreetingBanner(
                  user: user,
                  subtitle: 'Visiting Consultants',
                  onAvatarTap: () {
                    if (user == null || user.isGuest) {
                      LoginRequiredModal.show(context);
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.profile);
                    }
                  },
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: PinnedHeaderDelegate(
                height: 62,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSlate),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        icon: Icon(Icons.search, color: AppColors.primary),
                        hintText: 'Search Name / Department',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/empty.gif', height: 170),
                    const Text(
                      'No Visiting Consultants Found',
                      style: TextStyle(color: AppColors.mutedSlate),
                    ),
                  ],
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) {
                              final c = filtered[idx];
                              final past = _isPastVisit(c);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderLight),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        ClipOval(
                                          child: Container(
                                            width: 66,
                                            height: 66,
                                            color: AppColors.bgBlueTint,
                                            child: CachedImageBox(
                                              imageUrl: c.photo,
                                              width: 66,
                                              height: 66,
                                              fit: BoxFit.cover,
                                              fallbackAsset:
                                                  'assets/images/doctor.png',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _capitalizeFirst(c.fullName),
                                                style: const TextStyle(
                                                  fontFamily: AppTheme.fontLatoBold,
                                                  fontSize: 18,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                _capitalizeFirst(c.department),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppColors.mutedSlate,
                                                ),
                                              ),
                                              if (c.qualifications.isNotEmpty)
                                                Text(
                                                  _capitalizeFirst(
                                                      c.qualifications),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    color: AppColors.mutedSlate,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.bgSoft,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    past
                                                        ? 'Past Visit'
                                                        : 'Visiting From',
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 15,
                                                      color: AppColors.darkText,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    _formatVisitingDate(c),
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      color: (!past &&
                                                              c.isActive)
                                                          ? AppColors.emeraldGreen
                                                          : AppColors.mutedSlate,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    '₹${c.fee.toStringAsFixed(0)}',
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 16,
                                                      color: AppColors.darkText,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  const Text(
                                                    'Consultation Fee',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color:
                                                          AppColors.mutedSlate,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Builder(
                                            builder: (context) {
                                              final unavailable =
                                                  _isUnavailable(c);
                                              return SizedBox(
                                                width: double.infinity,
                                                height: 44,
                                                child: ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor: unavailable
                                                        ? AppColors.disabledGrey
                                                        : AppColors.primary,
                                                    disabledBackgroundColor:
                                                        AppColors.disabledGrey,
                                                    foregroundColor:
                                                        AppColors.white,
                                                    disabledForegroundColor:
                                                        AppColors.white,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                  ),
                                                  onPressed: unavailable
                                                      ? null
                                                      : () {
                                                          Navigator.of(context)
                                                              .pushNamed(
                                                            AppRoutes.checkout,
                                                            arguments: {
                                                              'doctor': c,
                                                              'amount':
                                                                  (c.fee * 100)
                                                                      .round(),
                                                            },
                                                          );
                                                        },
                                                  child: Text(
                                                    unavailable
                                                        ? 'Not Available'
                                                        : 'Book Appointment  >',
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
          ],
        ),
      ),
    );
  }
}
