import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';
import '../../widgets/user_greeting_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firebase = FirebaseService();
  final _pageController = PageController(viewportFraction: 0.92);

  List<String> _banners = const [AppData.fallbackBannerUrl];
  int _activeBanner = 0;
  bool _updateRequired = false;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_banners.length <= 1 || !_pageController.hasClients) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadHomeData() async {
    final auth = context.read<AuthProvider>();
    final results = await Future.wait<dynamic>([
      auth.refreshUserFromFirestore(),
      _firebase.fetchActiveBanners(),
      _firebase.checkForceUpdate(),
    ]);
    if (!mounted) return;
    setState(() {
      _banners = results[1] as List<String>;
      _activeBanner = 0;
      _updateRequired = results[2] as bool;
    });
    _startAutoScroll();
  }

  void _navigateOrRequireLogin(String route) {
    final auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      LoginRequiredModal.show(context);
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final tabs = context.read<TabsController>();

    final services = [
      _ServiceCardItem(
        title: 'View\nProfile',
        asset: 'assets/images/user.png',
        onTap: () => _navigateOrRequireLogin(AppRoutes.profile),
      ),
      _ServiceCardItem(
        title: 'Doctor\nAppointment',
        asset: 'assets/images/doctor.png',
        onTap: () => tabs.switchTab(2),
      ),
      _ServiceCardItem(
        title: 'Visiting\nConsultants',
        asset: 'assets/images/doctors.png',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.visitingConsultants),
      ),
      _ServiceCardItem(
        title: 'Order\nMedicines',
        asset: 'assets/images/pills.png',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.medicines),
      ),
      _ServiceCardItem(
        title: 'MRI &\nLab Tests',
        asset: 'assets/images/mri.png',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.mriTests),
      ),
      _ServiceCardItem(
        title: 'Upload\nPrescriptions',
        asset: 'assets/images/contact.png',
        onTap: () => _navigateOrRequireLogin(AppRoutes.prescriptions),
      ),
      _ServiceCardItem(
        title: 'Facilites &\nAmenities',
        asset: 'assets/images/surgery.png',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.facilities),
      ),
      _ServiceCardItem(
        title: 'Ambulance\nService',
        asset: 'assets/images/ambulance.png',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.ambulance),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: Stack(
        children: [
          RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadHomeData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting Banner
                  UserGreetingBanner(
                    user: user,
                    onAvatarTap: () => _navigateOrRequireLogin(AppRoutes.profile),
                  ),

                  // Banner Carousel (looping sideways slide matching APK Carousel)
                  SizedBox(
                    height: 175,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _banners.length > 1 ? null : _banners.length,
                      onPageChanged: (idx) {
                        if (_banners.isEmpty) return;
                        setState(() => _activeBanner = idx % _banners.length);
                      },
                      itemBuilder: (_, idx) {
                        final url = _banners[idx % _banners.length];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedImageBox(
                              imageUrl: url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 175,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_banners.length > 1) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_banners.length, (i) {
                        final active = i == _activeBanner;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active ? AppColors.primary : AppColors.borderGrey,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ],

                  // Popular Services
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 18, 18, 12),
                    child: Text(
                      'Popular Services',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 21,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: [
                        ...services.map((s) {
                          final width = (MediaQuery.of(context).size.width - 48) / 3;
                          return SizedBox(
                            width: width,
                            child: InkWell(
                              onTap: s.onTap,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 118,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0E000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      s.asset,
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.local_hospital,
                                        color: AppColors.primary,
                                        size: 36,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      s.title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 14.5,
                                        color: AppColors.darkText,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_updateRequired)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/images/update.png', height: 96),
                      const SizedBox(height: 14),
                      const Text(
                        'Update Required',
                        style: TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 21,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A newer version of Faith Hospital is available on Google Play.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedSlate),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => launchUrl(
                          Uri.parse(
                            'https://play.google.com/store/apps/details?id=faith.hospital.nagaland',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Image.asset('assets/images/playstore.png', height: 48),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => _updateRequired = false),
                        child: const Text(
                          'Later',
                          style: TextStyle(
                            color: AppColors.mutedSlate,
                            fontFamily: AppTheme.fontLatoBold,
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
    );
  }
}

class _ServiceCardItem {
  final String title;
  final String asset;
  final VoidCallback onTap;

  const _ServiceCardItem({
    required this.title,
    required this.asset,
    required this.onTap,
  });
}
