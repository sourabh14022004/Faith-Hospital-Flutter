import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../navigation/app_router.dart';
import '../../core/app_theme.dart';
import '../../models/medicine_model.dart';
import '../../services/auth_provider.dart';
import '../../services/cart_provider.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/login_required_modal.dart';


class ProductDetailsScreen extends StatefulWidget {
  final MedicineModel medicine;

  const ProductDetailsScreen({super.key, required this.medicine});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final PageController _pageController = PageController();
  Timer? _autoScrollTimer;
  int _activeSlide = 0;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    if (widget.medicine.photos.length > 1) {
      _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted || !_pageController.hasClients) return;
        final next = (_activeSlide + 1) % widget.medicine.photos.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final url in widget.medicine.photos) {
        if (url.startsWith('http://') || url.startsWith('https://')) {
          precacheImage(CachedNetworkImageProvider(url), context);
        }
      }
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.medicine;
    final cart = context.watch<CartProvider>();
    final qty = cart.quantityOf(med.id);
    final photos = med.photos.isNotEmpty ? med.photos : [''];
    final categoryDisplay = med.subCategory.isNotEmpty
        ? '${med.subCategory} - ${med.category}'
        : med.category;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: Back button on left, Notification & Cart on right
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TopIconButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Row(
                    children: [
                      _TopIconButton(
                        icon: Icons.notifications_none_rounded,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.notices),
                      ),
                      const SizedBox(width: 10),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _TopIconButton(
                            icon: Icons.shopping_cart_outlined,
                            onTap: () =>
                                Navigator.of(context).pushNamed(AppRoutes.cart),
                          ),
                          if (cart.totalCount > 0)
                            Positioned(
                              top: -4,
                              right: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${cart.totalCount}',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 10,
                                    fontFamily: AppTheme.fontLatoBold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Auto-scrolling Image Carousel + overlaid Add to Cart button
                    Stack(
                      children: [
                        Container(
                          height: 360,
                          width: double.infinity,
                          color: const Color(0xFFF2F2F2),
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: photos.length,
                            onPageChanged: (i) =>
                                setState(() => _activeSlide = i),
                            itemBuilder: (_, idx) => CachedImageBox(
                              imageUrl: photos[idx],
                              width: double.infinity,
                              height: 360,
                              fit: BoxFit.cover,
                              fallbackAsset: 'assets/images/pills.png',
                            ),
                          ),
                        ),
                        if (photos.length > 1)
                          Positioned(
                            left: 16,
                            bottom: 14,
                            child: Row(
                              children: List.generate(photos.length, (i) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 5),
                                  width: _activeSlide == i ? 16 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _activeSlide == i
                                        ? AppColors.primary
                                        : AppColors.white.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ),
                        Positioned(
                          right: 16,
                          bottom: 14,
                          child: _buildCartButton(context, med, cart, qty),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            med.medicine,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 25,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'by ${med.brand}',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 15.5,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${med.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 22,
                                  color: AppColors.darkText,
                                ),
                              ),
                              if (med.mrp > med.price) ...[
                                const SizedBox(width: 10),
                                Text(
                                  '₹${med.mrp.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.hintGrey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Inclusive all taxes',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(
                            height: 1,
                            color: Color(0xFFE5E7EB),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Product Details',
                            style: TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 18,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _DetailIconRow(
                            assetPath: 'assets/images/beauty.png',
                            label: 'Category:',
                            value: categoryDisplay.isEmpty ? '-' : categoryDisplay,
                          ),
                          const SizedBox(height: 12),
                          _DetailIconRow(
                            assetPath: 'assets/images/dosage.png',
                            label: 'Size / Dosage:',
                            value: med.size.isEmpty ? '-' : med.size,
                          ),
                          const SizedBox(height: 12),
                          _DetailIconRow(
                            assetPath: 'assets/images/prescription.png',
                            label: 'Require Prescription:',
                            value: med.isPrescription ? 'Yes' : 'No',
                          ),
                          if (med.description.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              med.description,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.mutedSlate,
                                height: 1.45,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          Row(
                            children: const [
                              Expanded(
                                child: _TrustBox(
                                  icon: Icons.workspace_premium_outlined,
                                  label: '100% Authentic',
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _TrustBox(
                                  icon: Icons.verified_user_outlined,
                                  label: 'Secure Payments',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartButton(
    BuildContext context,
    MedicineModel med,
    CartProvider cart,
    int qty,
  ) {
    if (med.isSoldOut) {
      return Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.disabledGrey,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'Sold Out',
          style: TextStyle(
            color: AppColors.white,
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 16,
          ),
        ),
      );
    }

    if (qty > 0) {
      return Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove, color: AppColors.white, size: 20),
              onPressed: () => cart.decrement(med.id),
            ),
            Text(
              '$qty',
              style: const TextStyle(
                color: AppColors.white,
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 16,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add, color: AppColors.white, size: 20),
              onPressed: () => cart.increment(med.id),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 3,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: () async {
        if (context.read<AuthProvider>().isGuest) {
          LoginRequiredModal.show(
            context,
            message: 'Please login or register to add medicines to your cart.',
          );
          return;
        }
        await cart.addMedicine(med);
      },
      child: const Text(
        'Add to Cart',
        style: TextStyle(
          fontFamily: AppTheme.fontLatoBold,
          fontSize: 16,
        ),
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }
}

class _DetailIconRow extends StatelessWidget {
  final String assetPath;
  final String label;
  final String value;

  const _DetailIconRow({
    required this.assetPath,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          assetPath,
          width: 20,
          height: 20,
          color: AppColors.darkText,
        ),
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

class _TrustBox extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustBox({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 14,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
