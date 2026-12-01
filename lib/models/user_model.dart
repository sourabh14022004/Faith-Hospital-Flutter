import '../core/app_data.dart';
import 'cart_item.dart';

class UserModel {
  final String docID;
  final String userID;
  final String fullName;
  final String email;
  final String phone;
  final String gender;
  final String dataset;
  final String dateCreated;
  final String type;
  final bool isActive;
  final bool isCompleted;
  final String? bloodGroup;
  final String? medicalHistory;
  final String? abha;
  final String? birthDate;
  final String? address;
  final String? district;
  final List<CartItem> cart;

  const UserModel({
    required this.docID,
    required this.userID,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.gender,
    required this.dataset,
    required this.dateCreated,
    required this.type,
    required this.isActive,
    this.isCompleted = false,
    this.bloodGroup,
    this.medicalHistory,
    this.abha,
    this.birthDate,
    this.address,
    this.district,
    this.cart = const [],
  });

  bool get isGuest => email == AppData.guestEmail;

  factory UserModel.guest() => UserModel.fromMap(AppData.guestUserMap);

  factory UserModel.fromMap(Map<String, dynamic> map, {String? fallbackDocId}) {
    final rawCart = map['cart'] is List ? (map['cart'] as List) : const [];
    return UserModel(
      docID: (map['docID'] ?? fallbackDocId ?? map['userID'] ?? '').toString(),
      userID: (map['userID'] ?? fallbackDocId ?? map['docID'] ?? '').toString(),
      fullName: (map['fullName'] ?? 'User').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      gender: (map['gender'] ?? 'Male').toString(),
      dataset: (map['dataset'] ?? AppData.defaultAvatarUrl).toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
      type: (map['type'] ?? 'Patient').toString(),
      isActive: map['isActive'] != false,
      isCompleted: map['isCompleted'] == true ||
          ((map['bloodGroup']?.toString().trim().isNotEmpty ?? false) &&
              (map['birthDate']?.toString().trim().isNotEmpty ?? false)),
      bloodGroup: map['bloodGroup']?.toString(),
      medicalHistory: map['medicalHistory']?.toString(),
      abha: map['abha']?.toString(),
      birthDate: map['birthDate']?.toString(),
      address: map['address']?.toString(),
      district: map['district']?.toString(),
      cart: rawCart
          .whereType<Map>()
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'docID': docID,
      'userID': userID,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'gender': gender,
      'dataset': dataset,
      'date_created': dateCreated,
      'type': type,
      'isActive': isActive,
      'isCompleted': isCompleted,
      if (bloodGroup != null) 'bloodGroup': bloodGroup,
      if (medicalHistory != null) 'medicalHistory': medicalHistory,
      if (abha != null) 'abha': abha,
      if (birthDate != null) 'birthDate': birthDate,
      if (address != null) 'address': address,
      if (district != null) 'district': district,
      'cart': cart.map((c) => c.toMap()).toList(),
    };
  }

  UserModel copyWith({
    String? docID,
    String? userID,
    String? fullName,
    String? email,
    String? phone,
    String? gender,
    String? dataset,
    String? dateCreated,
    String? type,
    bool? isActive,
    bool? isCompleted,
    String? bloodGroup,
    String? medicalHistory,
    String? abha,
    String? birthDate,
    String? address,
    String? district,
    List<CartItem>? cart,
  }) {
    return UserModel(
      docID: docID ?? this.docID,
      userID: userID ?? this.userID,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      dataset: dataset ?? this.dataset,
      dateCreated: dateCreated ?? this.dateCreated,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      isCompleted: isCompleted ?? this.isCompleted,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      abha: abha ?? this.abha,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      district: district ?? this.district,
      cart: cart ?? this.cart,
    );
  }
}
