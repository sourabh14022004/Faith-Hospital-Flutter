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

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final _firebase = FirebaseService();
  final _searchCtrl = TextEditingController();

  List<DoctorModel> _doctors = [];
  String _selectedType = 'All'; // All | Specialist | Super Specialist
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

  Future<void> _load({bool forceRefresh = false}) async {
    setState(() => _loading = true);
    try {
      final list = await _firebase.fetchDoctors(forceRefresh: forceRefresh);
      if (mounted) setState(() => _doctors = list);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  List<DoctorModel> get _filteredDoctors {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _doctors.where((d) {
      final matchesType =
          _selectedType == 'All' || d.specialist == _selectedType;
      if (!matchesType) return false;
      if (q.isEmpty) return true;
      return d.fullName.toLowerCase().contains(q) ||
          d.department.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final list = _filteredDoctors;
    const pills = [
      ('All', 'All Doctors'),
      ('Specialist', 'Specialists'),
      ('Super Specialist', 'Super Specialists'),
    ];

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
                  subtitle: 'Book Appointment',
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
                height: 118,
                child: Column(
                  children: [
                    Padding(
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
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: pills.map((p) {
                          final active = _selectedType == p.$1;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setState(() => _selectedType = p.$1),
                              borderRadius: BorderRadius.circular(22),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: AppColors.primary),
                                ),
                                child: Text(
                                  p.$2,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 13.5,
                                    color: active
                                        ? AppColors.white
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/empty.gif', height: 170),
                    const Text(
                      'No Doctors Found',
                      style: TextStyle(color: AppColors.mutedSlate),
                    ),
                  ],
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.builder(
                  itemCount: list.length,
                  itemBuilder: (_, idx) {
                              final doc = list[idx];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderLight),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        ClipOval(
                                          child: Container(
                                            width: 66,
                                            height: 66,
                                            color: AppColors.bgBlueTint,
                                            child: CachedImageBox(
                                              imageUrl: doc.photo,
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
                                                doc.fullName,
                                                style: const TextStyle(
                                                  fontFamily: AppTheme.fontLatoBold,
                                                  fontSize: 18,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                doc.department,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppColors.mutedSlate,
                                                ),
                                              ),
                                              if (doc.qualifications.isNotEmpty)
                                                Text(
                                                  doc.qualifications,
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
                                                    doc.specialist,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 15,
                                                      color: AppColors.darkText,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  const Text(
                                                    'Available Now',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 13.5,
                                                      color: AppColors.emerald,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    '₹${doc.fee.toStringAsFixed(0)}',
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
                                          SizedBox(
                                            width: double.infinity,
                                            height: 44,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor:
                                                    AppColors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              onPressed: () =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                AppRoutes.checkout,
                                                arguments: {
                                                  'doctor': doc,
                                                  'amount':
                                                      (doc.fee * 100).round(),
                                                },
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Book Appointment',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppTheme.fontLatoBold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  SizedBox(width: 8),
                                                  Icon(Icons.chevron_right,
                                                      size: 20),
                                                ],
                                              ),
                                            ),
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
