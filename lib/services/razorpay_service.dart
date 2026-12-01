import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/app_data.dart';

class RazorpayCaptureResult {
  final bool captured;
  final String? errorMessage;

  const RazorpayCaptureResult({
    required this.captured,
    this.errorMessage,
  });
}

class RazorpayService {
  final http.Client _httpClient;
  final Future<String?> Function()? idTokenProvider;

  RazorpayService({
    http.Client? httpClient,
    this.idTokenProvider,
  }) : _httpClient = httpClient ?? http.Client();

  Future<String?> _getFirebaseIdToken() async {
    if (idTokenProvider != null) {
      return idTokenProvider!();
    }
    return FirebaseAuth.instance.currentUser?.getIdToken();
  }

  /// Captures an authorized Razorpay payment via the backend Cloud Function
  /// so the Razorpay secret key never ships in the mobile client.
  Future<RazorpayCaptureResult> capturePayment({
    required String paymentId,
    required int amountInPaise,
  }) async {
    final idToken = await _getFirebaseIdToken();
    if (idToken == null || idToken.isEmpty) {
      return const RazorpayCaptureResult(
        captured: false,
        errorMessage: 'Please sign in again to verify payment',
      );
    }

    final uri = Uri.parse(AppData.razorpayCaptureFunctionUrl);
    try {
      final response = await _httpClient.post(
        uri,
        headers: {
          'Authorization': 'Bearer $idToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'paymentId': paymentId,
          'amountInPaise': amountInPaise,
          'currency': AppData.razorpayCurrency,
        }),
      );

      try {
        final body = jsonDecode(response.body);
        if (body is Map) {
          final captured = body['captured'] == true;
          if (response.statusCode >= 200 &&
              response.statusCode < 300 &&
              captured) {
            return const RazorpayCaptureResult(captured: true);
          }
          if (body['errorMessage'] != null) {
            return RazorpayCaptureResult(
              captured: false,
              errorMessage: body['errorMessage'].toString(),
            );
          }
        }
      } catch (_) {}

      return RazorpayCaptureResult(
        captured: false,
        errorMessage: 'Capture failed with status ${response.statusCode}',
      );
    } catch (e) {
      return RazorpayCaptureResult(
        captured: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Opens the Razorpay checkout sheet and returns the paymentId on success,
  /// or throws/returns null on cancel/error.
  Future<String?> openCheckout({
    required int amountInPaise,
    required String description,
    required String contact,
    required String email,
    required String prefillName,
  }) async {
    final razorpay = Razorpay();
    final completer = Completer<String?>();

    void handleSuccess(PaymentSuccessResponse res) {
      razorpay.clear();
      if (!completer.isCompleted) {
        completer.complete(res.paymentId);
      }
    }

    void handleError(PaymentFailureResponse res) {
      razorpay.clear();
      if (!completer.isCompleted) {
        completer.completeError(
          Exception(res.message ?? 'Payment cancelled or failed'),
        );
      }
    }

    void handleExternalWallet(ExternalWalletResponse res) {
      // No-op; user remains in Razorpay flow
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handleSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handleError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);

    final options = <String, dynamic>{
      'key': AppData.razorpayKey,
      'amount': amountInPaise,
      'currency': AppData.razorpayCurrency,
      'name': AppData.razorpayMerchantName,
      'description': description,
      'image': AppData.razorpayLogoUrl,
      'prefill': {
        'contact': contact,
        'email': email,
        'name': prefillName,
      },
      'theme': {
        'color': AppData.razorpayThemeColor,
      },
    };

    try {
      razorpay.open(options);
    } catch (e) {
      razorpay.clear();
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    }

    return completer.future;
  }
}
