import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../models/medicine_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/cart_provider.dart';
import '../../services/firebase_service.dart';
import '../../services/razorpay_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/bottom_sheet_dropdown.dart';
import '../../widgets/cached_image_box.dart';
import '../../widgets/loader_modal.dart';
import '../../widgets/login_required_modal.dart';
import '../../widgets/user_greeting_banner.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _firebase = FirebaseService();
  final _razorpay = RazorpayService();
  List<MedicineModel> _allMedicines = [];
  List<MedicineModel> _recommendations = [];
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    try {
      final list = await _firebase.fetchMedicines();
      if (mounted) {
        setState(() {
          _allMedicines = list;
          _recommendations = list.take(10).toList();
        });
      }
    } catch (_) {}
  }

  String _resolveCartItemPhoto(String currentPhoto, String id, String docId, String name) {
    if (currentPhoto.trim().isNotEmpty) return currentPhoto;
    for (final m in _allMedicines) {
      if ((id.isNotEmpty && (m.id == id || m.docID == id)) ||
          (docId.isNotEmpty && (m.docID == docId || m.id == docId)) ||
          (name.isNotEmpty && m.medicine.toLowerCase() == name.toLowerCase())) {
        if (m.primaryPhoto.isNotEmpty) return m.primaryPhoto;
      }
    }
    return '';
  }

  void _openAddressModal() {
    final user = context.read<AuthProvider>().user;
    final nameCtrl = TextEditingController(text: user?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    final addrCtrl = TextEditingController(text: user?.address ?? '');
    String district = AppData.districts.contains(user?.district)
        ? user!.district!
        : AppData.districts.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delivery Address',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    counterText: '',
                    labelText: 'Phone Number *',
                    hintText: 'Enter 10-digit Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addrCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Address *',
                    hintText: 'House Number / Floor / Landmark',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                BottomSheetDropdown<String>(
                  value: district,
                  hint: 'Select District',
                  sheetTitle: 'Select District',
                  decoration: const InputDecoration(
                    labelText: 'District *',
                    border: OutlineInputBorder(),
                  ),
                  items: AppData.districts,
                  onChanged: (v) {
                    if (v != null) setModalState(() => district = v);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          !RegExp(r'^\d{10}$').hasMatch(phoneCtrl.text.trim()) ||
                          addrCtrl.text.trim().isEmpty) {
                        AppToast.show(
                          context,
                          'Please fill all required address fields',
                          type: AppToastType.info,
                        );
                        return;
                      }
                      Navigator.of(ctx).pop();
                      await context.read<CartProvider>().saveDeliveryAddress(
                            fullName: nameCtrl.text,
                            phone: phoneCtrl.text,
                            address: addrCtrl.text,
                            district: district,
                          );
                    },
                    child: const Text(
                      'Save Address',
                      style: TextStyle(fontFamily: AppTheme.fontLatoBold),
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

  Future<void> _payAndConfirmOrder() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final user = auth.user;
    if (user == null || user.isGuest) {
      LoginRequiredModal.show(
        context,
        message: 'Please login or register to place your medicine order.',
      );
      return;
    }
    if (cart.items.isEmpty) return;
    if ((user.address ?? '').isEmpty || (user.district ?? '').isEmpty) {
      AppToast.show(context, 'Please add a delivery address', type: AppToastType.info);
      _openAddressModal();
      return;
    }

    final amountPaise = (cart.grandTotal * 100).round();
    setState(() => _processing = true);
    try {
      final paymentId = await _razorpay.openCheckout(
        amountInPaise: amountPaise,
        description: 'Medicines Order',
        contact: user.phone,
        email: user.email,
        prefillName: user.fullName,
      );
      if (paymentId == null || paymentId.isEmpty) {
        throw Exception('Missing payment ID');
      }

      final capture = await _razorpay.capturePayment(
        paymentId: paymentId,
        amountInPaise: amountPaise,
      );
      if (!capture.captured) {
        throw Exception(capture.errorMessage ?? 'Payment capture failed');
      }

      await _firebase.createMedicineOrder(
        user: user,
        items: cart.items,
        totalPrice: cart.totalPrice,
        discount: cart.totalDiscount,
        paymentId: paymentId,
      );
      await cart.clearCart();

      if (!mounted) return;
      AppToast.show(context, 'Order Placed Successfully', type: AppToastType.success);
      context.read<TabsController>().switchTab(1, ordersTab: 1);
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
    final user = context.watch<AuthProvider>().user;
    final cart = context.watch<CartProvider>();
    final hasAddress =
        (user?.address ?? '').isNotEmpty && (user?.district ?? '').isNotEmpty;

    return LoaderOverlay(
      visible: _processing,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: const AppHeader(whiteBackground: true),
        body: cart.items.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/empty.gif', height: 180),
                    const SizedBox(height: 12),
                    const Text(
                      'Your Cart is Empty',
                      style: TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                      ),
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed(AppRoutes.medicines),
                      child: const Text('Browse Medicines'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserGreetingBanner(
                      user: user,
                      subtitle: 'Checkout Cart',
                      onAvatarTap: () {
                        if (user == null || user.isGuest) {
                          LoginRequiredModal.show(context);
                        } else {
                          Navigator.of(context).pushNamed(AppRoutes.profile);
                        }
                      },
                    ),
                    ...List.generate(cart.items.length, (idx) {
                      final item = cart.items[idx];
                      final photoUrl = _resolveCartItemPhoto(
                        item.photo,
                        item.id,
                        item.docID,
                        item.medicine,
                      );
                      return Dismissible(
                        key: ObjectKey(item),
                        direction: DismissDirection.startToEnd,
                        background: Container(
                          padding: const EdgeInsets.only(left: 20),
                          color: AppColors.redBg,
                          alignment: Alignment.centerLeft,
                          child: Image.asset(
                            'assets/images/dustbin.png',
                            width: 34,
                            height: 34,
                          ),
                        ),
                        onDismissed: (_) => cart.removeItemAt(idx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.borderLight,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  color: AppColors.scaffoldBg,
                                  child: CachedImageBox(
                                    imageUrl: photoUrl,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    fallbackAsset: 'assets/images/pills.png',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.medicine,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 17,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${item.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: Color(0xFF000000),
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 17,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () => cart.decrement(item.id),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: item.qty <= 1
                                            ? const Color(0xFFDCDCDC)
                                            : AppColors.primary,
                                      ),
                                      child: const Icon(
                                        Icons.remove,
                                        size: 16,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      '${item.qty}',
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 18,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => cart.increment(item.id),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primary,
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        size: 16,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    if (_recommendations.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.fromLTRB(18, 18, 18, 10),
                        child: Text(
                          'People also bought',
                          style: TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 18,
                            color: Color(0xFF000000),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 174,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          itemCount: _recommendations.length,
                          itemBuilder: (_, idx) {
                            final rec = _recommendations[idx];
                            return Container(
                              width: 118,
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderSlate),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => Navigator.of(context).pushNamed(
                                  AppRoutes.productDetails,
                                  arguments: rec,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: CachedImageBox(
                                        imageUrl: rec.primaryPhoto,
                                        width: double.infinity,
                                        height: 92,
                                        fit: BoxFit.cover,
                                        fallbackAsset:
                                            'assets/images/pills.png',
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      rec.medicine,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 12,
                                        color: AppColors.darkText,
                                        height: 1.2,
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        Text(
                                          '₹${rec.price.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontFamily: AppTheme.fontLatoBold,
                                            fontSize: 12.5,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        if (rec.mrp > rec.price) ...[
                                          const SizedBox(width: 4),
                                          Text(
                                            '₹${rec.mrp.toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.mutedSlate,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (rec.size.isNotEmpty)
                                      Text(
                                        rec.size,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.mutedSlate,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    // Price Details Card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 18),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSlate),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Price Details',
                            style: TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 18.5,
                              color: Color(0xFF000000),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _PriceRow(
                            'Cart Total (${cart.totalCount} items)',
                            '₹${cart.totalPrice.toStringAsFixed(2)}',
                          ),
                          if (cart.totalDiscount > 0)
                            _PriceRow(
                              'Discount on MRP',
                              '- ₹${cart.totalDiscount.toStringAsFixed(2)}',
                              valueColor: AppColors.emeraldDark,
                            ),
                          _PriceRow(
                            'Shipping',
                            '₹${cart.shippingFee.toStringAsFixed(2)}',
                          ),
                          const Divider(height: 22, color: AppColors.borderLight),
                          _PriceRow(
                            'Total',
                            '₹${cart.grandTotal.toStringAsFixed(2)}',
                            bold: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    if (hasAddress) ...[
                      Container(
                        margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderSlate),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                color: AppColors.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Delivering to ${user!.district}',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontLatoBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    '${user.address} (${user.phone})',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      color: AppColors.mutedSlate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _openAddressModal,
                              child: const Text(
                                'Change',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _payAndConfirmOrder,
                            child: const Text(
                              'Pay & Confirm Order',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF000000),
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _openAddressModal,
                            child: const Text(
                              'Add Address',
                              style: TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _PriceRow(this.label, this.value, {this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: bold ? AppTheme.fontLatoBold : AppTheme.fontLatoRegular,
              fontSize: bold ? 18 : 16,
              color: bold ? AppColors.primary : AppColors.mutedSlate,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: bold ? AppTheme.fontLatoBold : AppTheme.fontLatoBold,
              fontSize: bold ? 18 : 16,
              color: valueColor ?? (bold ? AppColors.primary : AppColors.darkText),
            ),
          ),
        ],
      ),
    );
  }
}
