import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';
import 'cart_item.dart';

class AppointmentOrderModel {
  final String docID;
  final String userID;
  final String title; // doctorName or testName
  final String subtitle; // department or testCategory
  final double amount;
  final String status;
  final String patientName;
  final String patientGender;
  final String patientDOB;
  final String patientPhone;
  final String bookingDate;
  final String paymentID;
  final String dateCreated;
  final bool isLabTest;
  final int sortTimestamp;

  const AppointmentOrderModel({
    required this.docID,
    required this.userID,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.patientName,
    required this.patientGender,
    required this.patientDOB,
    required this.patientPhone,
    required this.bookingDate,
    required this.paymentID,
    required this.dateCreated,
    required this.isLabTest,
    required this.sortTimestamp,
  });

  factory AppointmentOrderModel.fromMap(
    Map<String, dynamic> map,
    String docId, {
    required bool isLabTest,
  }) {
    final rawAmount = map['amount'] ?? map['fee'] ?? map['price'] ?? 0;
    final createdRaw = map['createdAt'] ?? map['timestamp'] ?? map['date_created'];
    return AppointmentOrderModel(
      docID: (map['docID'] ?? docId).toString(),
      userID: (map['userID'] ?? '').toString(),
      title: isLabTest
          ? (map['testName'] ?? map['title'] ?? 'MRI Test').toString()
          : (map['doctorName'] ?? map['name'] ?? 'Doctor').toString(),
      subtitle: isLabTest
          ? (map['testCategory'] ?? 'MRI Scan').toString()
          : (map['department'] ?? '').toString(),
      amount: rawAmount is num
          ? rawAmount.toDouble()
          : (double.tryParse(rawAmount.toString()) ?? 0),
      status: (map['status'] ?? 'Pending').toString(),
      patientName: (map['patientName'] ?? map['userName'] ?? '').toString(),
      patientGender: (map['patientGender'] ?? '').toString(),
      patientDOB: (map['patientDOB'] ?? '').toString(),
      patientPhone: (map['patientPhone'] ?? map['phone'] ?? '').toString(),
      bookingDate: (map['bookingDate'] ?? '').toString(),
      paymentID: (map['paymentID'] ?? '').toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
      isLabTest: isLabTest,
      sortTimestamp: _extractMillis(createdRaw),
    );
  }

  static int _extractMillis(dynamic val) {
    if (val is int) return val;
    try {
      // Firestore Timestamp has millisecondsSinceEpoch
      final dynamic ms = (val as dynamic).millisecondsSinceEpoch;
      if (ms is int) return ms;
    } catch (_) {}
    return 0;
  }
}

class OrderStatusStyle {
  final String label;
  final Color color;
  final Color bgColor;
  final IconData icon;

  const OrderStatusStyle({
    required this.label,
    required this.color,
    required this.bgColor,
    required this.icon,
  });
}

class MedicineOrderModel {
  final String docID;
  final int orderID;
  final String userID;
  final String userName;
  final String phone;
  final String address;
  final String district;
  final List<CartItem> items;
  final double totalPrice;
  final double shippingFee;
  final double discount;
  final double grandTotal;
  final String paymentID;
  final String paymentMethod;
  final String status;
  final String otp;
  final String dateCreated;

  const MedicineOrderModel({
    required this.docID,
    required this.orderID,
    required this.userID,
    required this.userName,
    required this.phone,
    required this.address,
    required this.district,
    required this.items,
    required this.totalPrice,
    required this.shippingFee,
    required this.discount,
    required this.grandTotal,
    required this.paymentID,
    required this.paymentMethod,
    required this.status,
    required this.otp,
    required this.dateCreated,
  });

  factory MedicineOrderModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawItems = map['items'] is List ? (map['items'] as List) : const [];
    final rawOrderId = map['orderID'] ?? 0;
    final rawTotal = map['totalPrice'] ?? 0;
    final rawShipping = map['shippingFee'] ?? 70;
    final rawDiscount = map['discount'] ?? 0;
    final rawGrand = map['grandTotal'] ?? ( _toDouble(rawTotal) + _toDouble(rawShipping));
    return MedicineOrderModel(
      docID: (map['docID'] ?? docId).toString(),
      orderID: rawOrderId is num
          ? rawOrderId.toInt()
          : (int.tryParse(rawOrderId.toString()) ?? 0),
      userID: (map['userID'] ?? '').toString(),
      userName: (map['userName'] ?? map['fullName'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      district: (map['district'] ?? '').toString(),
      items: rawItems
          .whereType<Map>()
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalPrice: _toDouble(rawTotal),
      shippingFee: _toDouble(rawShipping),
      discount: _toDouble(rawDiscount),
      grandTotal: _toDouble(rawGrand),
      paymentID: (map['paymentID'] ?? '').toString(),
      paymentMethod: (map['paymentMethod'] ?? 'Online (Razorpay)').toString(),
      status: (map['status'] ?? 'Paid').toString(),
      otp: (map['otp'] ?? '').toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
    );
  }

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0);

  OrderStatusStyle get statusStyle {
    switch (status) {
      case 'Paid':
        return const OrderStatusStyle(
          label: 'Order Confirmed',
          color: AppColors.emerald,
          bgColor: AppColors.emeraldBg,
          icon: Icons.check_circle_outline,
        );
      case 'Awaiting':
        return const OrderStatusStyle(
          label: 'Awaiting Confirmation',
          color: AppColors.amber,
          bgColor: AppColors.amberSoft,
          icon: Icons.access_time,
        );
      case 'Shipped':
        return const OrderStatusStyle(
          label: 'Shipped',
          color: AppColors.skyBlue,
          bgColor: Color(0xFFE3F0FF),
          icon: Icons.local_shipping_outlined,
        );
      case 'Out for Delivery':
        return const OrderStatusStyle(
          label: 'Out for Delivery',
          color: AppColors.emerald,
          bgColor: AppColors.emeraldBg,
          icon: Icons.navigation_outlined,
        );
      case 'Delivered':
        return const OrderStatusStyle(
          label: 'Delivered',
          color: AppColors.emerald,
          bgColor: AppColors.emeraldBg,
          icon: Icons.check_circle_outline,
        );
      case 'Cancelled':
        return const OrderStatusStyle(
          label: 'Cancelled',
          color: AppColors.red,
          bgColor: AppColors.redBg,
          icon: Icons.cancel_outlined,
        );
      default:
        return OrderStatusStyle(
          label: status.isEmpty ? 'Processing' : status,
          color: const Color(0xFF666666),
          bgColor: const Color(0xFFF5F5F5),
          icon: Icons.inventory_2_outlined,
        );
    }
  }
}
