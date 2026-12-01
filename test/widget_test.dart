import 'dart:convert';
import 'package:faith_hospital_app/core/app_data.dart';
import 'package:faith_hospital_app/models/medicine_model.dart';
import 'package:faith_hospital_app/models/order_model.dart';
import 'package:faith_hospital_app/models/user_model.dart';
import 'package:faith_hospital_app/services/auth_provider.dart';
import 'package:faith_hospital_app/services/cart_provider.dart';
import 'package:faith_hospital_app/services/firebase_service.dart';
import 'package:faith_hospital_app/services/razorpay_service.dart';
import 'package:faith_hospital_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppData static datasets', () {
    test('contains all 22 hardcoded MRI tests and categories', () {
      expect(AppData.mriTests.length, 22);
      expect(AppData.mriCategories, [
        'All',
        'Head & Neck',
        'Spine',
        'Body',
        'Vascular',
        'Joints & Extremities',
      ]);

      final brain = AppData.mriTests.firstWhere((t) => t.id == 'mri_brain');
      expect(brain.name, 'MRI Brain');
      expect(brain.price, 7400);
      expect(brain.amountInPaise, 740000);
      expect(brain.iconUrl, AppData.mriIcons['neurology']);

      final tmj = AppData.mriTests.firstWhere((t) => t.id == 'mri_tmj');
      expect(tmj.iconUrl, AppData.mriIcons['dental']);

      final breast = AppData.mriTests.firstWhere((t) => t.id == 'mri_breast');
      expect(breast.iconUrl, AppData.mriIcons['oncology']);
    });

    test('contains exact facilities, departments, amenities, blood groups, districts', () {
      expect(AppData.diagnosticFacilities.length, 21);
      expect(AppData.hospitalDepartments.length, 18);
      expect(AppData.generalAmenities.length, 8);
      expect(AppData.amenityCards.length, 3);
      expect(AppData.bloodGroups, ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']);
      expect(AppData.districts, ['Dimapur', 'Chümoukedima']);
    });
  });

  group('Models', () {
    test('guest user matches expected guest identity', () {
      final guest = UserModel.guest();
      expect(guest.isGuest, isTrue);
      expect(guest.email, 'guest@faithhospital.co.in');
      expect(guest.userID, 'FqG1W5aZq3UqZ5XokBw1xhJYrr53');
    });

    test('medicine order status style maps statuses correctly', () {
      MedicineOrderModel mk(String status) => MedicineOrderModel.fromMap(
            {'orderID': 101, 'status': status},
            'doc1',
          );

      expect(mk('Paid').statusStyle.label, 'Order Confirmed');
      expect(mk('Awaiting').statusStyle.label, 'Awaiting Confirmation');
      expect(mk('Shipped').statusStyle.label, 'Shipped');
      expect(mk('Out for Delivery').statusStyle.label, 'Out for Delivery');
      expect(mk('Delivered').statusStyle.label, 'Delivered');
      expect(mk('Cancelled').statusStyle.label, 'Cancelled');
      expect(mk('Custom').statusStyle.label, 'Custom');
    });

    test('FirebaseService extracts banner URL from Firestore file field', () {
      expect(
        FirebaseService.extractBannerUrl({
          'is_active': true,
          'file': 'https://example.com/banner1.png',
        }),
        'https://example.com/banner1.png',
      );
    });
  });

  group('StorageService & CartProvider', () {
    test('persists user session and calculates cart totals accurately', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      final auth = AuthProvider(storage: storage);
      await auth.loginAsGuest();

      final loaded = await storage.getUserData();
      expect(loaded, isNotNull);
      expect(loaded!.isGuest, isTrue);

      final cart = CartProvider(auth);
      const med = MedicineModel(
        docID: 'med1',
        id: 'med1',
        medicine: 'Paracetamol 500mg',
        brand: 'Faith Pharma',
        category: 'Pain Relief',
        subCategory: 'Tablets',
        size: '10 Tabs',
        price: 80,
        mrp: 100,
        qty: 5,
        photos: [],
        isPrescription: false,
        description: 'Fever relief',
        isActive: true,
      );

      await cart.addMedicine(med);
      await cart.increment('med1');
      expect(cart.totalCount, 2);
      expect(cart.totalPrice, 160);
      expect(cart.totalDiscount, 40);
      expect(cart.shippingFee, 70);
      expect(cart.grandTotal, 230);

      await cart.decrement('med1');
      expect(cart.totalCount, 1);

      await cart.clearCart();
      expect(cart.items, isEmpty);
      expect(cart.shippingFee, 0);
    });
  });

  group('RazorpayService capture', () {
    test('sends Bearer Firebase token to Cloud Function and returns captured=true',
        () async {
      late http.Request capturedReq;
      final client = MockClient((req) async {
        capturedReq = req;
        return http.Response('{"captured":true}', 200);
      });

      final service = RazorpayService(
        httpClient: client,
        idTokenProvider: () async => 'firebase_jwt_123',
      );
      final res = await service.capturePayment(
        paymentId: 'pay_123',
        amountInPaise: 740000,
      );
      expect(res.captured, isTrue);
      expect(capturedReq.url.toString(), AppData.razorpayCaptureFunctionUrl);
      expect(capturedReq.headers['Authorization'], 'Bearer firebase_jwt_123');
      expect(jsonDecode(capturedReq.body), {
        'paymentId': 'pay_123',
        'amountInPaise': 740000,
        'currency': 'INR',
      });
    });

    test('fails cleanly when Firebase auth token is missing', () async {
      final client = MockClient((_) async => http.Response('{"captured":true}', 200));
      final service = RazorpayService(
        httpClient: client,
        idTokenProvider: () async => null,
      );
      final res = await service.capturePayment(
        paymentId: 'pay_123',
        amountInPaise: 50000,
      );
      expect(res.captured, isFalse);
      expect(res.errorMessage, isNotNull);
    });

    test('propagates backend error message on capture failure', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'captured': false, 'errorMessage': 'Invalid payment'}),
          400,
        );
      });
      final service = RazorpayService(
        httpClient: client,
        idTokenProvider: () async => 'firebase_jwt_123',
      );
      final res = await service.capturePayment(
        paymentId: 'pay_bad',
        amountInPaise: 50000,
      );
      expect(res.captured, isFalse);
      expect(res.errorMessage, 'Invalid payment');
    });
  });
}
