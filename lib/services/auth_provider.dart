import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final StorageService _storage;
  final FirebaseService _firebase;

  UserModel? _user;
  bool _isLoading = false;

  AuthProvider({
    StorageService? storage,
    FirebaseService? firebase,
  })  : _storage = storage ?? StorageService(),
        _firebase = firebase ?? FirebaseService();

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isGuest => _user?.isGuest ?? true;
  bool get isLoggedIn => _user != null && !_user!.isGuest;

  Future<UserModel?> loadFromStorage() async {
    _user = await _storage.getUserData();
    notifyListeners();
    return _user;
  }

  Future<void> setUser(UserModel user) async {
    _user = user;
    await _storage.saveUserData(user);
    notifyListeners();
  }

  Future<void> refreshUserFromFirestore() async {
    if (_user == null || _user!.email.isEmpty) return;
    try {
      final remote = await _firebase.fetchUserByEmail(_user!.email);
      if (remote != null) {
        _user = remote;
        await _storage.saveUserData(remote);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<UserModel> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final fetched = await _firebase.signInWithEmail(email, password);
      _user = fetched;
      await _storage.saveUserData(fetched);
      return fetched;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> loginAsGuest() async {
    final guest = UserModel.guest();
    _user = guest;
    await _storage.saveUserData(guest);
    notifyListeners();
    return guest;
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String gender,
    File? passportFile,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final created = await _firebase.registerUser(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        gender: gender,
        passportFile: passportFile,
      );
      _user = created;
      await _storage.saveUserData(created);
      return created;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserFields(Map<String, dynamic> fields) async {
    if (_user == null) return;
    final previous = _user!;
    final merged = {...previous.toMap(), ...fields};
    _user = UserModel.fromMap(merged, fallbackDocId: previous.docID);
    notifyListeners();
    await _storage.saveUserData(_user!);
    if (!previous.isGuest && previous.docID.isNotEmpty) {
      await _firebase.updateUserFields(previous.docID, fields);
    }
  }

  Future<void> logout() async {
    try {
      await _firebase.signOut();
    } catch (_) {}
    await _storage.clearUserData();
    _user = null;
    notifyListeners();
  }
}
