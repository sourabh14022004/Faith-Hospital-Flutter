import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/order_model.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/cached_image_box.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _firebase = FirebaseService();
  final _receiptKey = GlobalKey();

  int _activeTab = 0; // 0 = Appointments, 1 = Medicine Orders
  List<AppointmentOrderModel> _appointments = [];
  List<MedicineOrderModel> _medicineOrders = [];
  MedicineOrderModel? _selectedOrder;
  final Set<String> _expandedAppointments = {};
  bool _loading = true;
  int _lastSyncedOrdersTab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final uid = context.read<AuthProvider>().user?.userID ?? '';
      if (uid.isNotEmpty) {
        final results = await Future.wait([
          _firebase.fetchUserAppointmentsAndLabs(uid),
          _firebase.fetchUserMedicineOrders(uid),
        ]);
        if (mounted) {
          setState(() {
            _appointments = results[0] as List<AppointmentOrderModel>;
            _medicineOrders = results[1] as List<MedicineOrderModel>;
          });
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _downloadReceipt(MedicineOrderModel order) async {
    try {
      final boundary = _receiptKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/faith_receipt_${order.orderID}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          title: 'Download Order Receipt',
        ),
      );
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Unable to share receipt: $e', type: AppToastType.info);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desiredTab = context.watch<TabsController>().ordersInitialTab;
    if (desiredTab != _lastSyncedOrdersTab) {
      _lastSyncedOrdersTab = desiredTab;
      _activeTab = desiredTab;
      _selectedOrder = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }

    if (_selectedOrder != null) {
      return _buildOrderDetails(_selectedOrder!);
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _TopTabBtn(
                    label: 'Appointments',
                    active: _activeTab == 0,
                    isFirst: true,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                ),
                Expanded(
                  child: _TopTabBtn(
                    label: 'Medicine  Orders',
                    active: _activeTab == 1,
                    isFirst: false,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _activeTab == 0
                        ? _buildAppointmentsList()
                        : _buildMedicineOrdersList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentsList() {
    if (_appointments.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Image.asset('assets/images/empty_transparent.png', height: 170),
          const Center(
            child: Text(
              'No Appointments Found',
              style: TextStyle(color: AppColors.mutedSlate),
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _appointments.length,
      itemBuilder: (_, idx) {
        final item = _appointments[idx];
        final open = _expandedAppointments.contains(item.docID);
        final isPending = item.status.toLowerCase() == 'pending';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => setState(() {
                  if (open) {
                    _expandedAppointments.remove(item.docID);
                  } else {
                    _expandedAppointments.add(item.docID);
                  }
                }),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 18,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.subtitle} • Paid ₹${item.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPending ? AppColors.amberBg : AppColors.emeraldMint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.status,
                        style: TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 14,
                          color: isPending ? AppColors.amber : AppColors.emeraldDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
              if (open) ...[
                const Divider(height: 18),
                _KeyVal('Patient Name', item.patientName),
                _KeyVal('Gender', item.patientGender),
                _KeyVal('DOB', item.patientDOB),
                _KeyVal('Phone', item.patientPhone),
                _KeyVal('Booking Date', item.bookingDate),
                if (item.paymentID.isNotEmpty) _KeyVal('Payment ID', item.paymentID),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildMedicineOrdersList() {
    if (_medicineOrders.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Image.asset('assets/images/empty.gif', height: 170),
          const Center(
            child: Text(
              'No Medicine Orders Found',
              style: TextStyle(color: AppColors.mutedSlate),
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _medicineOrders.length,
      itemBuilder: (_, idx) {
        final order = _medicineOrders[idx];
        final st = order.statusStyle;
        return InkWell(
          onTap: () => setState(() => _selectedOrder = order),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #${order.orderID}',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: st.bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(st.icon, size: 13, color: st.color),
                          const SizedBox(width: 4),
                          Text(
                            st.label,
                            style: TextStyle(
                              color: st.color,
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (order.items.isNotEmpty)
                  SizedBox(
                    height: 46,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: order.items.length,
                      itemBuilder: (_, j) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedImageBox(
                            imageUrl: order.items[j].photo,
                            width: 46,
                            height: 46,
                            fit: BoxFit.contain,
                            fallbackAsset: 'assets/images/pills.png',
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${order.items.length} items • ₹${order.grandTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        color: AppColors.darkText,
                      ),
                    ),
                    if (order.otp.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.bgBlueTint,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.borderSlate),
                        ),
                        child: Text(
                          'OTP: ${order.otp}',
                          style: const TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 14,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderDetails(MedicineOrderModel order) {
    final st = order.statusStyle;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                  onPressed: () => setState(() => _selectedOrder = null),
                ),
                const Text(
                  'Order Details',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 21,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RepaintBoundary(
              key: _receiptKey,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order.orderID}',
                          style: const TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: st.bgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            st.label,
                            style: TextStyle(
                              color: st.color,
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.dateCreated,
                      style: const TextStyle(color: AppColors.mutedSlate, fontSize: 14.5),
                    ),
                    const Divider(height: 22),
                    ...order.items.map(
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            CachedImageBox(
                              imageUrl: i.photo,
                              width: 44,
                              height: 44,
                              fit: BoxFit.contain,
                              fallbackAsset: 'assets/images/pills.png',
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${i.medicine} x${i.qty}',
                                style: const TextStyle(fontFamily: AppTheme.fontLatoBold),
                              ),
                            ),
                            Text('₹${(i.price * i.qty).toStringAsFixed(0)}'),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 20),
                    _KeyVal('Payment Method', order.paymentMethod),
                    _KeyVal('Delivery District', order.district),
                    _KeyVal('Address', order.address),
                    if (order.otp.isNotEmpty) _KeyVal('Delivery OTP', order.otp),
                    _KeyVal('Total Paid', '₹${order.grandTotal.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _downloadReceipt(order),
                icon: const Icon(Icons.download_outlined),
                label: const Text(
                  'Download Receipt',
                  style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopTabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final bool isFirst;
  final VoidCallback onTap;

  const _TopTabBtn({
    required this.label,
    required this.active,
    required this.isFirst,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: isFirst
              ? const BorderRadius.horizontal(left: Radius.circular(10))
              : const BorderRadius.horizontal(right: Radius.circular(10)),
          border: Border.all(color: AppColors.primary),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            color: active ? AppColors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _KeyVal extends StatelessWidget {
  final String label;
  final String value;

  const _KeyVal(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedSlate, fontSize: 15)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontFamily: AppTheme.fontLatoBold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
