class CartItem {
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
  final String photo;
  final bool isPrescription;
  final int availableQty;

  const CartItem({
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
    required this.photo,
    required this.isPrescription,
    required this.availableQty,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    final photos = map['photos'] is List
        ? (map['photos'] as List)
        : (map['images'] is List
            ? (map['images'] as List)
            : (map['files'] is List ? (map['files'] as List) : const []));
    String rawPhoto = '';
    for (final candidate in [
      map['photo'],
      map['image'],
      map['file'],
      map['img'],
      map['url'],
      map['thumbnail'],
      if (photos.isNotEmpty) photos.first,
    ]) {
      final s = candidate?.toString().trim() ?? '';
      if (s.isNotEmpty) {
        rawPhoto = s;
        break;
      }
    }
    return CartItem(
      docID: (map['docID'] ?? map['id'] ?? '').toString(),
      id: (map['id'] ?? map['docID'] ?? '').toString(),
      medicine: (map['medicine'] ?? map['name'] ?? '').toString(),
      brand: (map['brand'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      subCategory: (map['subCategory'] ?? '').toString(),
      size: (map['size'] ?? '').toString(),
      price: _toDouble(map['price']),
      mrp: _toDouble(map['mrp'], fallback: _toDouble(map['price'])),
      qty: _toInt(map['qty'], fallback: 1),
      photo: rawPhoto,
      isPrescription: map['isPrescription'] == true,
      availableQty: _toInt(map['availableQty'] ?? map['stock'] ?? 99, fallback: 99),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'docID': docID,
      'id': id,
      'medicine': medicine,
      'brand': brand,
      'category': category,
      'subCategory': subCategory,
      'size': size,
      'price': price,
      'mrp': mrp,
      'qty': qty,
      'photo': photo,
      'isPrescription': isPrescription,
      'availableQty': availableQty,
    };
  }

  CartItem copyWith({int? qty}) {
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
      qty: qty ?? this.qty,
      photo: photo,
      isPrescription: isPrescription,
      availableQty: availableQty,
    );
  }

  static double _toDouble(dynamic val, {double fallback = 0}) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '') ?? fallback;
  }

  static int _toInt(dynamic val, {int fallback = 0}) {
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }
}
