import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/medicine_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/cart_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';
import '../../widgets/pinned_header_delegate.dart';
import '../../widgets/user_greeting_banner.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  final _firebase = FirebaseService();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<MedicineModel> _allMedicines = [];
  List<MedicineModel>? _fullCatalogCache;
  Map<String, List<String>> _categoryClusters = {};
  List<String> _selectedCategories = [];
  final Set<String> _precachedUrls = {};
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool _hasMore = true;
  bool _loadingMore = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadData();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 250 &&
        !_loading &&
        !_loadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _lastDoc = null;
      _hasMore = true;
    });
    try {
      final results = await Future.wait([
        _firebase.fetchMedicinesPage(
          limit: 20,
          subCategories: _selectedCategories.isEmpty ? null : _selectedCategories,
          forceRefresh: forceRefresh,
        ),
        _categoryClusters.isEmpty
            ? _firebase.fetchMedicineCategoryClusters(forceRefresh: forceRefresh)
            : Future.value(_categoryClusters),
      ]);
      final page = results[0] as PagedResult<MedicineModel>;
      if (mounted) {
        setState(() {
          _allMedicines = page.items;
          _lastDoc = page.lastDoc;
          _hasMore = page.hasMore;
          _categoryClusters = results[1] as Map<String, List<String>>;
        });
        _precacheMedicineImages(page.items);
        if (_fullCatalogCache == null || forceRefresh) {
          _warmCatalogInBackground(forceRefresh: forceRefresh);
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _warmCatalogInBackground({bool forceRefresh = false}) async {
    try {
      final all = await _firebase.fetchMedicines(forceRefresh: forceRefresh);
      if (!mounted) return;
      _fullCatalogCache = all;
      _precacheMedicineImages(all.take(24));
    } catch (_) {}
  }

  void _precacheMedicineImages(Iterable<MedicineModel> items) {
    if (!mounted) return;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final tileW = (MediaQuery.sizeOf(context).width - 48) / 3;
    final memW = (tileW * dpr).round().clamp(32, 1200);
    for (final med in items) {
      final url = med.primaryPhoto;
      if (url.isEmpty ||
          (!url.startsWith('http://') && !url.startsWith('https://')) ||
          !_precachedUrls.add(url)) {
        continue;
      }
      precacheImage(
        ResizeImage.resizeIfNeeded(memW, null, CachedNetworkImageProvider(url)),
        context,
      );
    }
  }

  void _applyCategoryFilter(List<String> categories) {
    if (_fullCatalogCache != null) {
      final filtered = categories.isEmpty
          ? _fullCatalogCache!
          : _fullCatalogCache!
              .where(
                (m) =>
                    categories.contains(m.subCategory) ||
                    categories.contains(m.category),
              )
              .toList();
      setState(() {
        _selectedCategories = categories;
        _allMedicines = filtered;
        _hasMore = false;
        _loading = false;
      });
      _precacheMedicineImages(filtered.take(18));
    } else {
      setState(() => _selectedCategories = categories);
      _loadData();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _firebase.fetchMedicinesPage(
        limit: 20,
        lastDoc: _lastDoc,
        subCategories: _selectedCategories.isEmpty ? null : _selectedCategories,
      );
      if (mounted) {
        setState(() {
          _allMedicines = [..._allMedicines, ...page.items];
          _lastDoc = page.lastDoc;
          _hasMore = page.hasMore;
        });
        _precacheMedicineImages(page.items);
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingMore = false);
  }

  List<MedicineModel> get _filteredMedicines {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _allMedicines.where((m) {
      final matchesCategory = _selectedCategories.isEmpty ||
          _selectedCategories.contains(m.subCategory) ||
          _selectedCategories.contains(m.category);
      if (!matchesCategory) return false;
      if (q.isEmpty) return true;
      return m.medicine.toLowerCase().contains(q) ||
          m.brand.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
    }).toList();
  }

  void _openFilterModal() {
    final temp = List<String>.from(_selectedCategories);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.72,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter by Categories',
                        style: TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 19,
                          color: AppColors.darkText,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.darkText),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected: ${temp.length} items',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedSlate,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setModalState(() => temp.clear()),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            color: AppColors.linkBlue,
                            fontFamily: AppTheme.fontLatoBold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    children: _categoryClusters.entries.map((entry) {
                      final parent = entry.key;
                      final subs = entry.value;
                      return ExpansionTile(
                        title: Text(
                          parent,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 15.5,
                            color: AppColors.darkText,
                          ),
                        ),
                        iconColor: AppColors.linkBlue,
                        collapsedIconColor: AppColors.linkBlue,
                        children: subs.map((sub) {
                          final checked = temp.contains(sub);
                          return InkWell(
                            onTap: () {
                              setModalState(() {
                                if (checked) {
                                  temp.remove(sub);
                                } else {
                                  temp.add(sub);
                                  if (_fullCatalogCache != null) {
                                    _precacheMedicineImages(
                                      _fullCatalogCache!
                                          .where(
                                            (m) =>
                                                m.subCategory == sub ||
                                                m.category == sub,
                                          )
                                          .take(12),
                                    );
                                  }
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 11, 16, 11),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: checked
                                          ? AppColors.linkBlue
                                          : Colors.transparent,
                                      border: checked
                                          ? null
                                          : Border.all(
                                              color: AppColors.linkBlue,
                                              width: 1.8,
                                            ),
                                    ),
                                    child: checked
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: AppColors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      sub,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoRegular,
                                        fontSize: 14.5,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.darkText,
                              side: const BorderSide(color: AppColors.borderGrey),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF000000),
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _applyCategoryFilter(temp);
                            },
                            child: Text(
                              'Apply (${temp.length})',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onAddPressed(MedicineModel med) async {
    if (context.read<AuthProvider>().isGuest) {
      LoginRequiredModal.show(
        context,
        message: 'Please login or register to add medicines to your cart.',
      );
      return;
    }
    await context.read<CartProvider>().addMedicine(med);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final cart = context.watch<CartProvider>();
    final list = _filteredMedicines;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const AppHeader(whiteBackground: true),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => _loadData(forceRefresh: true),
            child: CustomScrollView(
              controller: _scrollCtrl,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: UserGreetingBanner(
                    user: user,
                    subtitle: 'Order Medicines',
                    onAvatarTap: () {
                      if (user == null || user.isGuest) {
                        LoginRequiredModal.show(context);
                      } else {
                        Navigator.of(context).pushNamed(AppRoutes.profile);
                      }
                    },
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: PinnedHeaderDelegate(
                    height: _selectedCategories.isNotEmpty ? 128 : 60,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderSlate),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            icon: Icon(Icons.search, color: AppColors.darkText),
                            hintText: 'Search',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        InkWell(
                          onTap: _openFilterModal,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFF000000),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.tune, color: AppColors.white),
                          ),
                        ),
                        if (_selectedCategories.isNotEmpty)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: AppColors.red,
                              child: Text(
                                '${_selectedCategories.length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.white,
                                  fontFamily: AppTheme.fontLatoBold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              if (_selectedCategories.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Active Filters (${_selectedCategories.length})',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 13.5,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _applyCategoryFilter([]),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 13,
                                color: AppColors.linkBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 30,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedCategories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final cat = _selectedCategories.elementAt(idx);
                            return InkWell(
                              onTap: () {
                                final updated = List<String>.from(_selectedCategories)
                                  ..remove(cat);
                                _applyCategoryFilter(updated);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F3F5),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      cat,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: AppColors.mutedSlate,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),

              if (_loading)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                  sliver: SliverGrid.builder(
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.645,
                    ),
                    itemBuilder: (_, _) => const _MedicineSkeletonCard(),
                  ),
                )
              else if (list.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/empty.gif', height: 160),
                      const Text(
                        'No Medicines Found',
                        style: TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          color: AppColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    6,
                    14,
                    cart.totalCount > 0 ? 86 : 20,
                  ),
                  sliver: SliverGrid.builder(
                    itemCount: list.length + (_loadingMore ? 3 : 0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.56,
                    ),
                    itemBuilder: (_, idx) {
                      if (idx >= list.length) {
                        return const _MedicineSkeletonCard();
                      }
                      final med = list[idx];
                      final qtyInCart = cart.quantityOf(med.id);
                      return _MedicineCard(
                        medicine: med,
                        qtyInCart: qtyInCart,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.productDetails,
                          arguments: med,
                        ),
                        onAdd: () => _onAddPressed(med),
                        onIncrement: () => cart.increment(med.id),
                        onDecrement: () => cart.decrement(med.id),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),

          if (cart.totalCount > 0)
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: InkWell(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.cart),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${cart.totalCount} ${cart.totalCount == 1 ? 'Item' : 'Items'} | ₹${cart.totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 16,
                        ),
                      ),
                      const Row(
                        children: [
                          Text(
                            'View Cart',
                            style: TextStyle(
                              color: AppColors.white,
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, color: AppColors.white, size: 18),
                        ],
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

class _MedicineSkeletonCard extends StatelessWidget {
  const _MedicineSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 0.92,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSlate),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 12,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 12,
          width: 48,
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final int qtyInCart;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _MedicineCard({
    required this.medicine,
    required this.qtyInCart,
    required this.onTap,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.92,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderSlate),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedImageBox(
                      imageUrl: medicine.primaryPhoto,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      fallbackAsset: 'assets/images/pills.png',
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: medicine.isSoldOut
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.disabledGrey,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Sold Out',
                            style: TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 10.5,
                              color: AppColors.white,
                            ),
                          ),
                        )
                      : qtyInCart > 0
                          ? Container(
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: onDecrement,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 6),
                                      child: Icon(Icons.remove,
                                          color: AppColors.white, size: 14),
                                    ),
                                  ),
                                  Text(
                                    '$qtyInCart',
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontFamily: AppTheme.fontLatoBold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: onIncrement,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 6),
                                      child: Icon(Icons.add,
                                          color: AppColors.white, size: 14),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : InkWell(
                              onTap: onAdd,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'ADD',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontLatoBold,
                                    fontSize: 13,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '₹${medicine.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 14.5,
                  color: AppColors.darkText,
                ),
              ),
              if (medicine.mrp > medicine.price) ...[
                const SizedBox(width: 5),
                Text(
                  '₹${medicine.mrp.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedSlate,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            medicine.medicine,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.darkText,
              height: 1.2,
            ),
          ),
          if (medicine.size.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF5EBDC),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                medicine.size,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 11,
                  color: Color(0xFF7C5A2B),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
