import 'dart:io';

import 'package:flutter/material.dart';

import '../locator.dart';
import '../model/konusma.dart';
import '../model/mesaj.dart';
import '../model/user.dart';
import '../notification_handler.dart';
import '../repository/user_repository.dart';
import '../services/auth_base.dart';

enum ViewState { idle, busy }

class UserModel with ChangeNotifier implements AuthBase {
  /// ================================
  /// DEPEES
  /// ================================
  final UserRepository _userRepository = locator<UserRepository>();

  /// ================================
  /// STATE
  /// ================================
  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  set state(ViewState value) {
    _state = value;
    notifyListeners();
  }




  /// ================================
  /// USER
  /// ================================
  AppUser? _user;
  AppUser? get user => _user;


  void _setUser(AppUser? user) {
    _user = user;
    notifyListeners();
  }

  /// ================================
  /// FORM ERRORS
  /// ================================
  String? emailHataMesaji;
  String? sifreHataMesaji;

  /// ================================
  /// CONSTRUCTOR
  /// ================================
  UserModel() {
    getCurrentUser();
  }

  /// ================================
  /// AUTH METHODS
  /// ================================
  @override
  Future<AppUser?> getCurrentUser() async {
    try {
      state = ViewState.busy;
      final user = await _userRepository.getCurrentUser();
      _setUser(user);
      return _user;
    } catch (e) {
      debugPrint("getCurrentUser hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<bool> signOut() async {
    try {
      state = ViewState.busy;
      final sonuc = await _userRepository.signOut();
      _user = null;
      return sonuc;
    } catch (e) {
      debugPrint("signOut hata: $e");
      return false;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<AppUser?> singInAnonymously() async {
    try {
      state = ViewState.busy;
      final user = await _userRepository.singInAnonymously();
      _setUser(user);

      return _user;
    } catch (e) {
      debugPrint("anonymous login hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      state = ViewState.busy;
      final AppUser? user =
      await _userRepository.signInWithGoogle();
      _setUser(user); // 🔥 KRİTİK SATIR
      if (user != null) {
        await NotificationHandler().initializeWithUser();
      }
      return _user;
    } catch (e) {
      debugPrint("google login hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<AppUser?> signInWithFacebook() async {
    try {
      state = ViewState.busy;
      final user = await _userRepository.signInWithFacebook();
      _setUser(user);
      return _user;
    } catch (e) {
      debugPrint("facebook login hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<AppUser?> createUserWithEmailandPassword(
      String email,
      String sifre,
      ) async {
    if (!_emailSifreKontrol(email, sifre)) return null;

    try {
      state = ViewState.busy;
      final user =
      await _userRepository.createUserWithEmailandPassword(email, sifre);
      _setUser(user);
      return _user;
    } catch (e) {
      debugPrint("create user hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  @override
  Future<AppUser?> signInWithEmailandPassword(
      String email,
      String sifre,
      ) async {
    if (!_emailSifreKontrol(email, sifre)) return null;

    try {
      state = ViewState.busy;
      final user =
      await _userRepository.signInWithEmailandPassword(email, sifre);
      _setUser(user);
      return _user;
    } catch (e) {
      debugPrint("email login hata: $e");
      return null;
    } finally {
      state = ViewState.idle;
    }
  }

  /// ================================
  /// VALIDATION
  /// ================================
  bool _emailSifreKontrol(String email, String sifre) {
    bool sonuc = true;

    if (sifre.length < 6) {
      sifreHataMesaji = "Şifre en az 6 karakter olmalı";
      sonuc = false;
    } else {
      sifreHataMesaji = null;
    }

    if (!email.contains('@')) {
      emailHataMesaji = "Geçersiz email adresi";
      sonuc = false;
    } else {
      emailHataMesaji = null;
    }

    notifyListeners();
    return sonuc;
  }

  /// ================================
  /// USER UPDATE
  /// ================================
  Future<bool> updateUserName(
      String userID,
      String yeniUserName,
      ) async {
    final sonuc =
    await _userRepository.updateUserName(userID, yeniUserName);
    if (sonuc && _user != null) {
      _user!.userName = yeniUserName;
      notifyListeners();
    }
    return sonuc;
  }

  /// ================================
  /// FILE UPLOAD
  /// ================================
  Future<String?> uploadFile(
      String userID,
      String fileType,
      File profilFoto,
      ) async {
    return await _userRepository.uploadFile(
      userID,
      fileType,
      profilFoto,
    );
  }

  /// ================================
  /// CHAT & CONVERSATIONS
  /// ================================
  Stream<List<Mesaj>> getMessages(
      String currentUserID,
      String sohbetEdilenUserID,
      ) {
    return _userRepository.getMessages(
      currentUserID,
      sohbetEdilenUserID,
    );
  }

  Future<List<Konusma>> getAllConversations(String userID) async {
    return await _userRepository.getAllConversations(userID);
  }
}
