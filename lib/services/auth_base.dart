import 'package:sohbet_arkadasim/model/user.dart';

/// Authentication katmanı için temel sözleşme (interface)
///
/// Firebase, FakeAuth, MockAuth gibi tüm auth servisleri
/// bu interface'i implement eder
abstract class AuthBase {

  /// Uygulamada şu an giriş yapmış kullanıcıyı döner
  /// Kullanıcı yoksa -> null
  Future<AppUser?> getCurrentUser();

  /// Anonim giriş
  /// Başarısız olursa -> null
  Future<AppUser?> singInAnonymously();

  /// Tüm platformlardan çıkış
  Future<bool> signOut();

  /// Google ile giriş
  /// Kullanıcı iptal ederse -> null
  Future<AppUser?> signInWithGoogle();

  /// Facebook ile giriş
  /// Kullanıcı iptal ederse -> null
  Future<AppUser?> signInWithFacebook();

  /// Email & Şifre ile giriş
  /// Hatalıysa -> null
  Future<AppUser?> signInWithEmailandPassword(
      String email,
      String sifre,
      );

  /// Email & Şifre ile kullanıcı oluşturma
  /// Başarısız olursa -> null
  Future<AppUser?> createUserWithEmailandPassword(
      String email,
      String sifre,
      );
}
