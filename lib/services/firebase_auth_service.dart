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

    return AppUser(
      userId: user.uid,
      email: user.email ?? '',
      userName: user.displayName,
      profilURL: user.photoURL,
    );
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
      await _googleSignIn.disconnect();
      await _googleSignIn.signOut();
      await FacebookAuth.instance.logOut();
      await _firebaseAuth.signOut();
      isInitialize = false;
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

  static Future<void> _initSignIn() async {
    if (!isInitialize) {
      await _googleSignIn.initialize(
        serverClientId:
            '36785847668-oag4h9rojse41es6mcp5qnr5umf27g2r.apps.googleusercontent.com',
      );
    }
    isInitialize = true;
  }

  /// ✅ GOOGLE İLE GİRİŞ (YENİ API)
  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      await _initSignIn();

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      final authorizationClient = googleUser.authorizationClient;

      GoogleSignInClientAuthorization? authorization = await authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final accessToken = authorization?.accessToken;

      if (accessToken == null) {
        final authorization2 = await authorizationClient.authorizationForScopes(
          ['email', 'profile'],
        );

        if (authorization2?.accessToken == null) {
          throw FirebaseAuthException(code: 'error', message: 'error');
        }

        authorization = authorization2;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);

      final user = userCredential.user;
      if (user == null) return null;

      return AppUser(
        userId: user.uid,
        email: user.email ?? '',
        userName: user.displayName ?? 'Google Kullanıcısı',
        profilURL: user.photoURL ?? 'https://i.pravatar.cc/300',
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
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) {
        print("❌ Facebook giriş iptal edildi");
        return null;
      }

      final accessToken = result.accessToken;
      if (accessToken == null) {
        print("❌ Facebook access token null");
        return null;
      }

      final credential = FacebookAuthProvider.credential(
        accessToken.tokenString,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      return _userFromFirebase(userCredential.user);
    } catch (e, s) {
      print("🔥 Facebook giriş hata: $e");
      print(s);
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
