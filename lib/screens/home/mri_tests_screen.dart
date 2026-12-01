import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../models/mri_test_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';
import '../../widgets/pinned_header_delegate.dart';
import '../../widgets/user_greeting_banner.dart';

class MriTestsScreen extends StatefulWidget {
  const MriTestsScreen({super.key});

  @override
  State<MriTestsScreen> createState() => _MriTestsScreenState();
}

class _MriTestsScreenState extends State<MriTestsScreen> {
  final _searchCtrl = TextEditingController();
  final _priceFmt = NumberFormat('#,##0');
  String _activeCategory = 'All';
  List<MriTestModel> _tests = List<MriTestModel>.from(AppData.mriTests);

  @override
  void initState() {
    super.initState();
    _loadTests();
  }

  Future<void> _loadTests({bool forceRefresh = false}) async {
    try {
      final fetched =
          await FirebaseService().fetchMriTests(forceRefresh: forceRefresh);
      if (mounted && fetched.isNotEmpty) {
        setState(() => _tests = fetched);
      }
    } catch (_) {
      // Keep fallback AppData.mriTests when Firebase is unavailable (e.g. offline/tests).
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final cats = <String>[...AppData.mriCategories];
    for (final t in _tests) {
      if (t.category.isNotEmpty && !cats.contains(t.category)) {
        cats.add(t.category);
      }
    }
    return cats;
  }

  List<MriTestModel> get _filteredTests {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _tests.where((test) {
      final matchesCat =
          _activeCategory == 'All' || test.category == _activeCategory;
      if (!matchesCat) return false;
      if (q.isEmpty) return true;
      return test.name.toLowerCase().contains(q) ||
          test.description.toLowerCase().contains(q) ||
          test.category.toLowerCase().contains(q);
    }).toList();
  }

  String? _categoryIconUrl(String cat) {
    switch (cat) {
      case 'Head & Neck':
        return AppData.mriIcons['neurology'];
      case 'Spine':
        return AppData.mriIcons['orthopedics'];
      case 'Body':
        return AppData.mriIcons['nephrology'];
      case 'Vascular':
        return AppData.mriIcons['cardiology'];
      case 'Joints & Extremities':
        return AppData.mriIcons['orthopedics'];
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final list = _filteredTests;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(whiteBackground: true),
      body: RefreshIndicator(
        onRefresh: () => _loadTests(forceRefresh: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.white,
                child: UserGreetingBanner(
                  user: user,
                  subtitle: 'MRI & Lab Tests',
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
                        hintText: 'Search MRI Tests',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (_, idx) {
                      final cat = _categories[idx];
                      final active = _activeCategory == cat;
                      final iconUrl = _categoryIconUrl(cat);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => setState(() => _activeCategory = cat),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active ? AppColors.primary : AppColors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.borderSlate,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (iconUrl != null) ...[
                                  CachedImageBox(
                                    imageUrl: iconUrl,
                                    width: 18,
                                    height: 18,
                                    fit: BoxFit.contain,
                                    fallbackAsset: 'assets/images/mri.png',
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  cat,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 13.5,
                                    color: active
                                        ? AppColors.white
                                        : AppColors.darkText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

          // Count + active filter row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${list.length} Tests Available',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 13.5,
                      color: AppColors.mutedSlate,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.tune, size: 15, color: AppColors.mutedSlate),
                      const SizedBox(width: 4),
                      Text(
                        _activeCategory,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 13.5,
                          color: AppColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            sliver: SliverList.builder(
              itemCount: list.length,
              itemBuilder: (_, idx) {
                final test = list[idx];
                final style = test.categoryStyle;
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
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
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F5FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFDCE7FB)),
                            ),
                            alignment: Alignment.center,
                            child: CachedImageBox(
                              imageUrl: test.iconUrl,
                              width: 34,
                              height: 34,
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
                                    color: style.bg,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: style.border),
                                  ),
                                  child: Text(
                                    test.category,
                                    style: TextStyle(
                                      color: style.text,
                                      fontFamily: AppTheme.fontLatoBold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  test.name,
                                  style: const TextStyle(
                                    color: AppColors.darkSlate,
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  test.description,
                                  style: const TextStyle(
                                    color: AppColors.mutedSlate,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSlate,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.monitor_heart_outlined,
                                    size: 14, color: AppColors.primary),
                                SizedBox(width: 4),
                                Text(
                                  '1.5T MRI',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppTheme.fontLatoBold,
                                    color: AppColors.darkSlate,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.access_time,
                                    size: 14, color: AppColors.primary),
                                SizedBox(width: 4),
                                Text(
                                  '24-48h Report',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppTheme.fontLatoBold,
                                    color: AppColors.darkSlate,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.verified,
                                    size: 14, color: AppColors.emeraldGreen),
                                SizedBox(width: 4),
                                Text(
                                  'Verified Lab',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppTheme.fontLatoBold,
                                    color: AppColors.emeraldGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TEST FEE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontFamily: AppTheme.fontLatoBold,
                                  color: AppColors.mutedSlate,
                                ),
                              ),
                              Text(
                                '₹${_priceFmt.format(test.price)}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 21,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AppRoutes.mriCheckout,
                              arguments: {
                                'item': test,
                                'amount': test.amountInPaise,
                              },
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Book Test',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 14.5,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(Icons.arrow_forward, size: 16),
                              ],
                            ),
                          ),
                        ],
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
