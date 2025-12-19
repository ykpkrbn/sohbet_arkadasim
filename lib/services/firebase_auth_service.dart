import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../model/user.dart';
import 'auth_base.dart';

/// Firebase Authentication işlemlerini yöneten servis
class FirebaseAuthService implements AuthBase {
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool isInitialize = false;

  /// Firebase User -> AppUser dönüşümü
  AppUser? _userFromFirebase(User? user) {
    if (user == null) return null;

    return AppUser(userId: user.uid, email: user.email ?? '');
  }

  /// Uygulamada giriş yapmış kullanıcıyı döner
  @override
  Future<AppUser?> getCurrentUser() async {
    try {
      return _userFromFirebase(_firebaseAuth.currentUser);
    } catch (e) {
      print("🔥 getCurrentUser hata: $e");
      return null;
    }
  }

  /// Çıkış (Firebase + Google + Facebook)
  @override
  Future<bool> signOut() async {
    try {
      await _googleSignIn.signOut();
      await FacebookAuth.instance.logOut();
      await _firebaseAuth.signOut();
      return true;
    } catch (e) {
      print("🔥 signOut hata: $e");
      return false;
    }
  }

  /// Anonim giriş
  @override
  Future<AppUser?> singInAnonymously() async {
    try {
      final result = await _firebaseAuth.signInAnonymously();
      return _userFromFirebase(result.user);
    } catch (e) {
      print("🔥 Anonim giriş hata: $e");
      return null;
    }
  }

  static Future<void> initSignIn() async {
    if (!isInitialize) {
      await _googleSignIn.initialize(
        serverClientId:
            '535394484092-ha01sjvnj6j4l5562qvordfqp2ehl53r.apps.googleusercontent.com',
      );
    }
    isInitialize = true;
  }

  /// ✅ GOOGLE İLE GİRİŞ (YENİ API)
  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      await initSignIn();

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      final idToken = googleUser.authentication.idToken;
      final authorizationClient = googleUser.authorizationClient;

      GoogleSignInClientAuthorization? authorization = await authorizationClient.
      authorizationForScopes(
        ['email', 'profile'],
      );

      final accessToken = authorization?.accessToken;

      if (accessToken == null) {
        final authorization2 =
        await authorizationClient.authorizationForScopes(
          ['email', 'profile'],
        );

        if (authorization2 == null) {
          throw FirebaseAuthException(code: 'error', message: 'error');
        }
        authorization = authorization2;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

      final User? user = userCredential.user;
      if (user == null) return null;

      final userDoc =
      FirebaseFirestore.instance.collection('users').doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          'uid': user.uid,
          'email': user.email ?? '',
          'name': user.displayName ?? '',
          'photoUrl': user.photoURL ?? '',
          'provider': 'google',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      /// 🔥 BURASI ÖNEMLİ — AppUser DÖNDÜRÜYORUZ
      return AppUser(
        userId: user.uid,
        email: user.email ?? '',
        userName: user.displayName ?? "Google Kullanıcısı",
        profilURL: user.photoURL ?? '',
      );
    } catch (e) {
      print('🔥 Google SignIn Error: $e');
      return null;
    }
  }


  /// Facebook ile giriş
  @override
  Future<AppUser?> signInWithFacebook() async {
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) {
        print("❌ Facebook giriş iptal edildi");
        return null;
      }

      final credential = FacebookAuthProvider.credential(
        result.accessToken!.tokenString,
      );

      final firebaseResult = await _firebaseAuth.signInWithCredential(
        credential,
      );

      return _userFromFirebase(firebaseResult.user);
    } catch (e) {
      print("🔥 Facebook giriş hata: $e");
      return null;
    }
  }

  /// Email & Şifre ile kullanıcı oluşturma
  @override
  Future<AppUser?> createUserWithEmailandPassword(
    String email,
    String sifre,
  ) async {
    try {
      final result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: sifre,
      );

      return _userFromFirebase(result.user);
    } catch (e) {
      print("🔥 Kullanıcı oluşturma hata: $e");
      return null;
    }
  }

  /// Email & Şifre ile giriş
  @override
  Future<AppUser?> signInWithEmailandPassword(
    String email,
    String sifre,
  ) async {
    try {
      final result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: sifre,
      );

      return _userFromFirebase(result.user);
    } catch (e) {
      print("🔥 Email giriş hata: $e");
      return null;
    }
  }
}
