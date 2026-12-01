import 'cart_item.dart';

class MedicineModel {
  final String docID;
  final String id;
  final String medicine;
  final String brand;
  final String category;
  final String subCategory;
  final String size;
  final double price;
  final double mrp;
  final int qty;
  final List<String> photos;
  final bool isPrescription;
  final String description;
  final bool isActive;

  const MedicineModel({
    required this.docID,
    required this.id,
    required this.medicine,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.size,
    required this.price,
    required this.mrp,
    required this.qty,
    required this.photos,
    required this.isPrescription,
    required this.description,
    required this.isActive,
  });

  String get primaryPhoto => photos.isNotEmpty ? photos.first : '';
  bool get isSoldOut => qty <= 0;
  double get savings => (mrp - price) > 0 ? (mrp - price) : 0;

  factory MedicineModel.fromMap(Map<String, dynamic> map, String docId) {
    final List<String> photoList = [];
    if (map['photos'] is List) {
      for (final p in map['photos'] as List) {
        if (p != null && p.toString().trim().isNotEmpty) {
          photoList.add(p.toString().trim());
        }
      }
    }
    if (photoList.isEmpty) {
      for (final key in ['photo', 'image', 'img', 'url']) {
        final v = map[key]?.toString().trim() ?? '';
        if (v.isNotEmpty) {
          photoList.add(v);
          break;
        }
      }
    }
    final rawPrice = map['price'] ?? 0;
    final rawMrp = map['mrp'] ?? rawPrice;
    final rawQty = map['qty'] ??
        map['quantity'] ??
        map['stock'] ??
        map['availableQty'] ??
        map['available_qty'];
    final int parsedQty;
    final statusStr = map['status']?.toString().trim().toLowerCase() ?? '';
    final isMarkedUnavailable = map['isSoldOut'] == true ||
        map['inStock'] == false ||
        map['isAvailable'] == false ||
        map['available'] == false ||
        map['isUnavailable'] == true ||
        statusStr == 'unavailable' ||
        statusStr == 'out_of_stock' ||
        statusStr == 'sold_out';
    if (isMarkedUnavailable) {
      parsedQty = 0;
    } else if (rawQty == null) {
      parsedQty = 99;
    } else if (rawQty is num) {
      parsedQty = rawQty.toInt();
    } else {
      parsedQty = int.tryParse(rawQty.toString()) ?? 99;
    }
    return MedicineModel(
      docID: (map['docID'] ?? docId).toString(),
      id: (map['id'] ?? docId).toString(),
      medicine: (map['medicine'] ?? map['name'] ?? '').toString(),
      brand: (map['brand'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      subCategory: (map['subCategory'] ?? '').toString(),
      size: (map['size'] ?? '').toString(),
      price: rawPrice is num ? rawPrice.toDouble() : (double.tryParse(rawPrice.toString()) ?? 0),
      mrp: rawMrp is num ? rawMrp.toDouble() : (double.tryParse(rawMrp.toString()) ?? 0),
      qty: parsedQty,
      photos: photoList,
      isPrescription: map['isPrescription'] == true,
      description: (map['description'] ?? '').toString(),
      isActive: map['isActive'] != false,
    );
  }

  CartItem toCartItem({int quantity = 1}) {
    return CartItem(
      docID: docID,
      id: id,
      medicine: medicine,
      brand: brand,
      category: category,
      subCategory: subCategory,
      size: size,
      price: price,
      mrp: mrp,
      qty: quantity,
      photo: primaryPhoto,
      isPrescription: isPrescription,
      availableQty: qty > 0 ? qty : 99,
    );
  }
}
