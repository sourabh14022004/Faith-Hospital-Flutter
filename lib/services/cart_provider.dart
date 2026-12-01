import 'package:flutter/foundation.dart';
import '../core/app_data.dart';
import '../models/cart_item.dart';
import '../models/medicine_model.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

class CartProvider extends ChangeNotifier {
  final AuthProvider _authProvider;

  CartProvider(this._authProvider);

  List<CartItem> get items => _authProvider.user?.cart ?? const [];

  int get totalCount => items.fold(0, (sum, item) => sum + item.qty);

  double get totalPrice =>
      items.fold(0.0, (sum, item) => sum + (item.price * item.qty));

  double get totalMrp =>
      items.fold(0.0, (sum, item) => sum + (item.mrp * item.qty));

  double get totalDiscount =>
      (totalMrp - totalPrice) > 0 ? (totalMrp - totalPrice) : 0.0;

  double get shippingFee => items.isEmpty ? 0.0 : AppData.shippingFee.toDouble();

  double get grandTotal => totalPrice + shippingFee;

  int quantityOf(String medicineIdOrDocId) {
    for (final item in items) {
      if (item.id == medicineIdOrDocId || item.docID == medicineIdOrDocId) {
        return item.qty;
      }
    }
    return 0;
  }

  Future<void> addMedicine(MedicineModel med) async {
    final current = List<CartItem>.from(items);
    final idx = current.indexWhere(
      (c) => c.id == med.id || c.docID == med.docID,
    );
    if (idx >= 0) {
      final existing = current[idx];
      if (existing.qty < existing.availableQty) {
        current[idx] = existing.copyWith(qty: existing.qty + 1);
      }
    } else {
      current.add(med.toCartItem(quantity: 1));
    }
    await _persistCart(current);
  }

  Future<void> increment(String idOrDocId) async {
    final current = List<CartItem>.from(items);
    final idx = current.indexWhere(
      (c) => c.id == idOrDocId || c.docID == idOrDocId,
    );
    if (idx >= 0) {
      final existing = current[idx];
      if (existing.qty < existing.availableQty) {
        current[idx] = existing.copyWith(qty: existing.qty + 1);
        await _persistCart(current);
      }
    }
  }

  Future<void> decrement(String idOrDocId) async {
    final current = List<CartItem>.from(items);
    final idx = current.indexWhere(
      (c) => c.id == idOrDocId || c.docID == idOrDocId,
    );
    if (idx >= 0) {
      final existing = current[idx];
      if (existing.qty > 1) {
        current[idx] = existing.copyWith(qty: existing.qty - 1);
      } else {
        current.removeAt(idx);
      }
      await _persistCart(current);
    }
  }

  Future<void> removeItem(String idOrDocId) async {
    final current = items
        .where((c) => c.id != idOrDocId && c.docID != idOrDocId)
        .toList();
    await _persistCart(current);
  }

  Future<void> removeItemAt(int index) async {
    if (index < 0 || index >= items.length) return;
    final current = List<CartItem>.from(items)..removeAt(index);
    await _persistCart(current);
  }

  Future<void> saveDeliveryAddress({
    required String fullName,
    required String phone,
    required String address,
    required String district,
  }) async {
    await _authProvider.updateUserFields({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'district': district,
    });
    notifyListeners();
  }

  Future<void> clearCart() async {
    await _persistCart(const []);
  }

  Future<void> _persistCart(List<CartItem> updated) async {
    final UserModel? u = _authProvider.user;
    if (u == null) return;
    await _authProvider.updateUserFields({
      'cart': updated.map((c) => c.toMap()).toList(),
    });
    notifyListeners();
  }
}
