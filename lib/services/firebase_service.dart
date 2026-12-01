import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import '../core/app_data.dart';
import '../models/cart_item.dart';
import '../models/community_models.dart';
import '../models/doctor_model.dart';
import '../models/helpline_model.dart';
import '../models/medicine_model.dart';
import '../models/mri_test_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

class PagedResult<T> {
  final List<T> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;

  const PagedResult({
    required this.items,
    required this.lastDoc,
    required this.hasMore,
  });
}

class _CacheEntry<T> {
  final T value;
  final DateTime timestamp;
  const _CacheEntry(this.value, this.timestamp);
}

class FirebaseService {
  static const Duration _cacheTtl = Duration(minutes: 5);
  static _CacheEntry<List<String>>? _bannersCache;
  static _CacheEntry<List<String>>? _medCategoriesCache;
  static _CacheEntry<List<DoctorModel>>? _doctorsCache;
  static _CacheEntry<List<DoctorModel>>? _consultantsCache;
  static _CacheEntry<List<MedicineModel>>? _medicinesCache;
  static _CacheEntry<List<MriTestModel>>? _mriTestsCache;
  static _CacheEntry<List<HelplineModel>>? _helplinesCache;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedDb;
  final FirebaseStorage? _injectedStorage;

  FirebaseService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    FirebaseStorage? storage,
  })  : _injectedAuth = auth,
        _injectedDb = db,
        _injectedStorage = storage;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _injectedDb ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _injectedStorage ?? FirebaseStorage.instance;

  static bool _isFresh(_CacheEntry<dynamic>? entry) =>
      entry != null && DateTime.now().difference(entry.timestamp) < _cacheTtl;

  Future<QuerySnapshot<Map<String, dynamic>>> _getCacheFirst(
    Query<Map<String, dynamic>> query, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      try {
        final cached = await query.get(const GetOptions(source: Source.cache));
        if (cached.docs.isNotEmpty) {
          return cached;
        }
      } catch (_) {}
    }
    return query.get(const GetOptions(source: Source.serverAndCache));
  }

  static String _ordinalSuffix(int day) {
    if (day % 10 == 1 && day != 11) return 'st';
    if (day % 10 == 2 && day != 12) return 'nd';
    if (day % 10 == 3 && day != 13) return 'rd';
    return 'th';
  }

  static String formatOrdinalDate(DateTime dt) {
    final day = dt.day;
    return '$day${_ordinalSuffix(day)} ${DateFormat('MMMM, yyyy').format(dt)}';
  }

  static DateTime? parseFlexibleDate(dynamic v) {
    if (v == null) return null;
    try {
      final dynamic dt = (v as dynamic).toDate();
      if (dt is DateTime) return dt;
    } catch (_) {}
    final raw = v.toString().trim();
    if (raw.isEmpty) return null;
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;

    final cleaned = raw
        .replaceAllMapped(
          RegExp(r'(\d+)(st|nd|rd|th)\b', caseSensitive: false),
          (m) => m.group(1)!,
        )
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    for (final pattern in [
      'd MMMM yyyy',
      'd MMM yyyy',
      'MMMM d yyyy',
      'MMM d yyyy',
    ]) {
      try {
        return DateFormat(pattern).parseStrict(cleaned);
      } catch (_) {}
    }
    return null;
  }

  static String? formatVisitingRange(dynamic fromRaw, dynamic tillRaw) {
    final from = parseFlexibleDate(fromRaw);
    final till = parseFlexibleDate(tillRaw);
    if (from == null && till == null) return null;
    if (from != null && till != null) {
      if (from.year == till.year && from.month == till.month) {
        if (from.day == till.day) {
          return '${till.day}${_ordinalSuffix(till.day)} ${DateFormat('MMMM yyyy').format(till)}';
        }
        return '${from.day}-${till.day}${_ordinalSuffix(till.day)} ${DateFormat('MMMM yyyy').format(till)}';
      }
      if (from.year == till.year) {
        return '${from.day}${_ordinalSuffix(from.day)} ${DateFormat('MMM').format(from)} - ${till.day}${_ordinalSuffix(till.day)} ${DateFormat('MMM yyyy').format(till)}';
      }
      return '${formatOrdinalDate(from)} - ${formatOrdinalDate(till)}';
    }
    final single = from ?? till!;
    return '${single.day}${_ordinalSuffix(single.day)} ${DateFormat('MMMM yyyy').format(single)}';
  }

  // -------------------- AUTH & USERS --------------------

  Future<UserModel?> fetchUserByEmail(String email) async {
    final snap = await _db
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final doc = snap.docs.first;
    final data = Map<String, dynamic>.from(doc.data());
    data['docID'] = data['docID'] ?? doc.id;
    return UserModel.fromMap(data, fallbackDocId: doc.id);
  }

  Future<UserModel> signInWithEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = await fetchUserByEmail(email.trim());
    if (user == null) {
      throw Exception('User record not found in Firestore');
    }
    return user;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<String> uploadPassportImage(File file, String userName) async {
    final cleanName = userName.replaceAll(RegExp(r'\s+'), '');
    final rand = 1000000 + Random().nextInt(9000000);
    final path = 'datasets/${cleanName}_passport_$rand.jpg';
    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<UserModel> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String gender,
    File? passportFile,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user?.uid ?? '';
    String datasetUrl = AppData.defaultAvatarUrl;
    if (passportFile != null) {
      try {
        datasetUrl = await uploadPassportImage(passportFile, fullName);
      } catch (_) {
        datasetUrl = AppData.defaultAvatarUrl;
      }
    }

    final dateCreated = formatOrdinalDate(DateTime.now());
    final docRef = _db.collection('users').doc();
    final map = <String, dynamic>{
      'docID': docRef.id,
      'userID': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'gender': gender,
      'dataset': datasetUrl,
      'date_created': dateCreated,
      'type': 'Patient',
      'isActive': true,
      'isCompleted': false,
      'cart': <Map<String, dynamic>>[],
    };
    await docRef.set(map);
    return UserModel.fromMap(map, fallbackDocId: docRef.id);
  }

  Future<void> updateUserFields(String docID, Map<String, dynamic> fields) async {
    await _db
        .collection('users')
        .doc(docID)
        .set(fields, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // -------------------- BANNERS & VERSION --------------------

  Future<bool> checkForceUpdate() async {
    try {
      final snap = await _db
          .collection('version')
          .where('os', isEqualTo: 'Android')
          .get();
      for (final doc in snap.docs) {
        final d = doc.data();
        final code = d['versionCode'];
        final int ver = code is num
            ? code.toInt()
            : (int.tryParse(code?.toString() ?? '') ?? 0);
        final priority = (d['priority'] ?? '').toString().toUpperCase();
        if (ver > AppData.currentVersionCode && priority == 'HIGH') {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  static String extractBannerUrl(Map<String, dynamic> data) {
    return (data['file'] ?? data['image'] ?? data['url'] ?? data['photo'] ?? '')
        .toString();
  }

  Future<List<String>> fetchActiveBanners({bool forceRefresh = false}) async {
    if (!forceRefresh && _isFresh(_bannersCache)) {
      return _bannersCache!.value;
    }
    try {
      final snap = await _getCacheFirst(
        _db.collection('banners').where('is_active', isEqualTo: true),
        forceRefresh: forceRefresh,
      );
      final urls = <String>[];
      for (final doc in snap.docs) {
        final url = extractBannerUrl(doc.data());
        if (url.isNotEmpty) urls.add(url);
      }
      if (urls.isNotEmpty) {
        _bannersCache = _CacheEntry(urls, DateTime.now());
        return urls;
      }
    } catch (_) {}
    return const [AppData.fallbackBannerUrl];
  }

  // -------------------- DOCTORS & CONSULTANTS --------------------

  Future<List<DoctorModel>> fetchDoctors({bool forceRefresh = false}) async {
    if (!forceRefresh && _isFresh(_doctorsCache)) {
      return _doctorsCache!.value;
    }
    final snap = await _getCacheFirst(
      _db.collection('doctors').where('isActive', isEqualTo: true),
      forceRefresh: forceRefresh,
    );
    final list = snap.docs
        .map((d) => DoctorModel.fromMap(d.data(), d.id))
        .where((doc) =>
            doc.specialist == 'Specialist' ||
            doc.specialist == 'Super Specialist' ||
            doc.specialist == 'Generalist' ||
            doc.specialist.isEmpty)
        .toList();
    list.sort((a, b) => a.fullName.compareTo(b.fullName));
    _doctorsCache = _CacheEntry(list, DateTime.now());
    return list;
  }

  Future<List<DoctorModel>> fetchVisitingConsultants({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _isFresh(_consultantsCache)) {
      return _consultantsCache!.value;
    }
    final snap = await _getCacheFirst(
      _db.collection('visiting_consultants'),
      forceRefresh: forceRefresh,
    );
    final list = snap.docs.map((d) => DoctorModel.fromMap(d.data(), d.id)).toList();
    _consultantsCache = _CacheEntry(list, DateTime.now());
    return list;
  }

  // -------------------- LAB & MRI TESTS --------------------

  Future<List<MriTestModel>> fetchMriTests({bool forceRefresh = false}) async {
    if (!forceRefresh && _isFresh(_mriTestsCache)) {
      return _mriTestsCache!.value;
    }
    final snap = await _getCacheFirst(
      _db.collection('test'),
      forceRefresh: forceRefresh,
    );
    final list = snap.docs
        .map((d) => MriTestModel.fromMap(d.data(), d.id))
        .where((t) => t.isActive && t.name.isNotEmpty)
        .toList();
    if (list.isEmpty) {
      return AppData.mriTests;
    }
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _mriTestsCache = _CacheEntry(list, DateTime.now());
    return list;
  }

  // -------------------- HELPLINES --------------------

  static const List<HelplineModel> defaultHelplines = [
    HelplineModel(
      id: 'helpdesk',
      title: 'Reception / Helpdesk',
      subtitle: AppData.helpdeskAddress,
      phone: AppData.helplineNumber,
      type: 'helpdesk',
      sortOrder: 1,
    ),
    HelplineModel(
      id: 'ambulance',
      title: 'Ambulance',
      subtitle: '24/7 Emergency Ambulance Service',
      phone: AppData.helplineNumber,
      type: 'ambulance',
      sortOrder: 2,
    ),
  ];

  Future<List<HelplineModel>> fetchHelplines({bool forceRefresh = false}) async {
    if (!forceRefresh && _isFresh(_helplinesCache)) {
      return _helplinesCache!.value;
    }
    final snap = await _getCacheFirst(
      _db.collection('helplines'),
      forceRefresh: forceRefresh,
    );
    final list = snap.docs
        .map((d) => HelplineModel.fromMap(d.data(), d.id))
        .where((h) => h.isActive && h.title.isNotEmpty && h.phone.isNotEmpty)
        .toList();
    if (list.isEmpty) {
      return defaultHelplines;
    }
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _helplinesCache = _CacheEntry(list, DateTime.now());
    return list;
  }

  // -------------------- MEDICINES & CATEGORIES --------------------

  Future<Map<String, List<String>>> fetchMedicineCategoryClusters({
    bool forceRefresh = false,
  }) async {
    final snap = await _getCacheFirst(
      _db.collection('medicine_categories'),
      forceRefresh: forceRefresh,
    );
    final Map<String, List<String>> clusters = {};
    for (final doc in snap.docs) {
      final d = doc.data();
      final parent = (d['category'] ?? d['name'] ?? 'Other').toString().trim();
      final sub = (d['subCategory'] ?? d['name'] ?? parent).toString().trim();
      if (parent.isEmpty) continue;
      final list = clusters.putIfAbsent(parent, () => []);
      if (sub.isNotEmpty && !list.contains(sub)) {
        list.add(sub);
      }
    }
    final sortedKeys = clusters.keys.toList()..sort();
    return {
      for (final k in sortedKeys) k: (clusters[k]!..sort()),
    };
  }

  Future<List<String>> fetchMedicineCategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _isFresh(_medCategoriesCache)) {
      return _medCategoriesCache!.value;
    }
    final snap = await _getCacheFirst(
      _db.collection('medicine_categories'),
      forceRefresh: forceRefresh,
    );
    final cats = <String>[];
    for (final doc in snap.docs) {
      final d = doc.data();
      final name = (d['subCategory'] ?? d['name'] ?? d['category'] ?? '').toString();
      if (name.isNotEmpty && !cats.contains(name)) {
        cats.add(name);
      }
    }
    _medCategoriesCache = _CacheEntry(cats, DateTime.now());
    return cats;
  }

  Future<PagedResult<MedicineModel>> fetchMedicinesPage({
    int limit = 20,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
    List<String>? subCategories,
    bool forceRefresh = false,
  }) async {
    Query<Map<String, dynamic>> query = _db.collection('medicines');
    if (subCategories != null && subCategories.isNotEmpty) {
      query = query.where('subCategory', whereIn: subCategories.take(10).toList());
    }
    query = query.limit(limit);
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }
    final snap = await _getCacheFirst(query, forceRefresh: forceRefresh);
    final items = snap.docs
        .map((d) => MedicineModel.fromMap(d.data(), d.id))
        .where((m) => m.isActive)
        .toList();
    return PagedResult<MedicineModel>(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == limit,
    );
  }

  Future<List<MedicineModel>> fetchMedicines({
    List<String>? subCategories,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        (subCategories == null || subCategories.isEmpty) &&
        _isFresh(_medicinesCache)) {
      return _medicinesCache!.value;
    }
    Query<Map<String, dynamic>> query = _db.collection('medicines');
    if (subCategories != null && subCategories.isNotEmpty) {
      // Firestore whereIn limit is 10
      query = query.where('subCategory', whereIn: subCategories.take(10).toList());
    }
    final snap = await _getCacheFirst(query, forceRefresh: forceRefresh);
    final list = snap.docs
        .map((d) => MedicineModel.fromMap(d.data(), d.id))
        .where((m) => m.isActive)
        .toList();
    if (subCategories == null || subCategories.isEmpty) {
      _medicinesCache = _CacheEntry(list, DateTime.now());
    }
    return list;
  }

  // -------------------- ORDERS & CHECKOUTS --------------------

  Future<int> getNextOrderId() async {
    final counterRef = _db.collection('counters').doc('orderID');
    return _db.runTransaction<int>((tx) async {
      final snap = await tx.get(counterRef);
      int current = 1000;
      if (snap.exists && snap.data() != null) {
        final val = snap.data()!['count'] ?? snap.data()!['orderID'] ?? snap.data()!['value'] ?? 1000;
        current = val is num ? val.toInt() : (int.tryParse(val.toString()) ?? 1000);
      }
      final next = current + 1;
      tx.set(counterRef, {'count': next, 'orderID': next}, SetOptions(merge: true));
      return next;
    });
  }

  Future<void> createMedicineOrder({
    required UserModel user,
    required List<CartItem> items,
    required double totalPrice,
    required double discount,
    required String paymentId,
  }) async {
    final orderId = await getNextOrderId();
    final otp = (1000 + Random().nextInt(9000)).toString();
    final docRef = _db.collection('medicine_orders').doc();
    await docRef.set({
      'docID': docRef.id,
      'orderID': orderId,
      'userID': user.userID,
      'userName': user.fullName,
      'phone': user.phone,
      'address': user.address ?? '',
      'district': user.district ?? '',
      'items': items.map((e) => e.toMap()).toList(),
      'totalPrice': totalPrice,
      'shippingFee': AppData.shippingFee,
      'discount': discount,
      'grandTotal': totalPrice + AppData.shippingFee,
      'paymentID': paymentId,
      'paymentMethod': 'Online (Razorpay)',
      'status': 'Paid',
      'otp': otp,
      'date_created': formatOrdinalDate(DateTime.now()),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> createDoctorAppointment({
    required UserModel user,
    required DoctorModel doctor,
    required String patientName,
    required String patientPhone,
    required String patientGender,
    required String patientDOB,
    required String bookingDate,
    required String paymentId,
    required double amountInRupees,
  }) async {
    final docRef = _db.collection('orders').doc();
    await docRef.set({
      'docID': docRef.id,
      'userID': user.userID,
      'doctorID': doctor.docID,
      'doctorName': doctor.fullName,
      'department': doctor.department,
      'patientName': patientName,
      'patientPhone': patientPhone,
      'patientGender': patientGender,
      'patientDOB': patientDOB,
      'bookingDate': bookingDate,
      'amount': amountInRupees,
      'paymentID': paymentId,
      'status': 'Pending',
      'isLabTest': false,
      'date_created': formatOrdinalDate(DateTime.now()),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> createMriBooking({
    required UserModel user,
    required String testId,
    required String testName,
    required String testCategory,
    required String patientName,
    required String patientPhone,
    required String patientGender,
    required String patientDOB,
    required String bookingDate,
    required String paymentId,
    required int amountInRupees,
  }) async {
    final docRef = _db.collection('lab_tests').doc();
    await docRef.set({
      'docID': docRef.id,
      'userID': user.userID,
      'testID': testId,
      'testName': testName,
      'testCategory': testCategory,
      'patientName': patientName,
      'patientPhone': patientPhone,
      'patientGender': patientGender,
      'patientDOB': patientDOB,
      'bookingDate': bookingDate,
      'amount': amountInRupees,
      'paymentID': paymentId,
      'status': 'Pending',
      'isLabTest': true,
      'date_created': formatOrdinalDate(DateTime.now()),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<AppointmentOrderModel>> fetchUserAppointmentsAndLabs(String userID) async {
    final ordersFuture = _db.collection('orders').where('userID', isEqualTo: userID).get();
    final labsFuture = _db.collection('lab_tests').where('userID', isEqualTo: userID).get();
    final results = await Future.wait([ordersFuture, labsFuture]);

    final combined = <AppointmentOrderModel>[
      ...results[0].docs.map(
            (d) => AppointmentOrderModel.fromMap(d.data(), d.id, isLabTest: false),
          ),
      ...results[1].docs.map(
            (d) => AppointmentOrderModel.fromMap(d.data(), d.id, isLabTest: true),
          ),
    ];
    combined.sort((a, b) => b.sortTimestamp.compareTo(a.sortTimestamp));
    return combined;
  }

  Future<List<MedicineOrderModel>> fetchUserMedicineOrders(String userID) async {
    final snap = await _db
        .collection('medicine_orders')
        .where('userID', isEqualTo: userID)
        .get();
    final list = snap.docs
        .map((d) => MedicineOrderModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.orderID.compareTo(a.orderID));
    return list;
  }

  // -------------------- PRESCRIPTIONS --------------------

  Future<List<PrescriptionModel>> fetchPrescriptions(String userID) async {
    final snap = await _db
        .collection('prescriptions')
        .where('userID', isEqualTo: userID)
        .get();
    return snap.docs
        .map((d) => PrescriptionModel.fromMap(d.data(), d.id))
        .toList()
        .reversed
        .toList();
  }

  Future<List<String>> fetchDoctorNames() async {
    final docs = await fetchDoctors();
    return docs.map((d) => d.fullName.startsWith('Dr.') ? d.fullName : 'Dr. ${d.fullName}').toList();
  }

  Future<void> addPrescription({
    required String userID,
    required String doctorName,
    required String date,
    required String remarks,
    required File imageFile,
  }) async {
    final cleanName = doctorName.replaceAll(RegExp(r'\s+'), '');
    final rand = 1000000 + Random().nextInt(9000000);
    final ref = _storage.ref().child('prescriptions/${cleanName}_$rand.jpg');
    await ref.putFile(imageFile);
    final photoUrl = await ref.getDownloadURL();

    final docRef = _db.collection('prescriptions').doc();
    await docRef.set({
      'docID': docRef.id,
      'userID': userID,
      'doctorName': doctorName,
      'date': date,
      'photo': photoUrl,
      'remarks': remarks,
      'date_created': formatOrdinalDate(DateTime.now()),
    });
  }

  Future<void> deletePrescription(PrescriptionModel item) async {
    if (item.photo.isNotEmpty) {
      try {
        await _storage.refFromURL(item.photo).delete();
      } catch (_) {}
    }
    await _db.collection('prescriptions').doc(item.docID).delete();
  }

  // -------------------- NOTICES --------------------

  Future<List<NoticeModel>> fetchNotices(String userID) async {
    final snap = await _db
        .collection('requests')
        .where('userID', isEqualTo: userID)
        .get();
    return snap.docs
        .map((d) => NoticeModel.fromMap(d.data(), d.id))
        .toList()
        .reversed
        .toList();
  }

  Future<void> updateNoticeStatus({
    required String docID,
    required String status,
    String remarks = '',
  }) async {
    await _db.collection('requests').doc(docID).set({
      'status': status,
      if (remarks.isNotEmpty) 'remarks': remarks,
    }, SetOptions(merge: true));
  }

  // -------------------- EVENTS --------------------

  Future<List<EventModel>> fetchEvents() async {
    final snap = await _db.collection('events').get();
    return snap.docs
        .map((d) => EventModel.fromMap(d.data(), d.id))
        .where((e) => e.isActive)
        .toList();
  }

  // -------------------- HELPDESK --------------------

  Future<List<HelpdeskModel>> fetchHelpdeskTickets(String phone) async {
    final snap = await _db
        .collection('helpdesk')
        .where('phone', isEqualTo: phone)
        .get();
    final list = snap.docs
        .map((d) => HelpdeskModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> submitHelpdeskTicket({
    required String fullName,
    required String phone,
    required String type,
    required String message,
  }) async {
    final docRef = _db.collection('helpdesk').doc();
    await docRef.set({
      'docID': docRef.id,
      'fullName': fullName,
      'phone': phone,
      'type': type,
      'message': message,
      'status': 'open',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteHelpdeskTicket(String docID) async {
    await _db.collection('helpdesk').doc(docID).delete();
  }
}
