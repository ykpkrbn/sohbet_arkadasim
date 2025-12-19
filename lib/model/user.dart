import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

/// AppUser modeli, uygulamadaki kullanıcıyı temsil eder.
/// Firestore'daki users koleksiyonuna karşılık gelir.
class AppUser {
  /// Kullanıcının benzersiz ID bilgisi (Firebase Auth UID)
  final String userId;

  /// Kullanıcının e-posta adresi
  final String email;

  /// Kullanıcının uygulama içindeki görünen adı
  String userName;

  /// Kullanıcının profil fotoğrafı URL bilgisi
  final String? profilURL;

  /// Kullanıcı hesabının oluşturulma tarihi
  /// Firestore server timestamp kullanılır
  final Timestamp createdAt;

  /// Kullanıcı bilgilerinin son güncellenme tarihi
  final Timestamp updatedAt;

  /// Kullanıcının seviye bilgisi (gamification, yetki vs.)
  final int seviye;

  // -------------------------------------------------
  // 🔹 Constructor
  // -------------------------------------------------

  /// Yeni kullanıcı oluşturulurken kullanılır
  AppUser({
    required this.userId,
    required this.email,
    String? userName,
    String? profilURL,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    int? seviye,
  }) : userName = userName ?? _generateUsernameFromEmail(email),

       profilURL =
           profilURL ??
           'https://emrealtunbilek.com/wp-content/uploads/2016/10/apple-icon-72x72.png',
       createdAt = createdAt ?? Timestamp.now(),
       updatedAt = updatedAt ?? Timestamp.now(),
       seviye = seviye ?? 1;

  // -------------------------------------------------
  // 🔹 Firestore işlemleri
  // -------------------------------------------------

  /// AppUser nesnesini Firestore'a yazılabilir Map yapısına çevirir
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'email': email,
      'userName': userName,
      'profilURL': profilURL,

      /// Server taraflı zaman kullanımı önerilir
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'seviye': seviye,
    };
  }

  /// Firestore'dan okunan Map yapısını AppUser nesnesine çevirir
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      userId: map['userId'],
      email: map['email'],
      userName: map['userName'],
      profilURL: map['profilURL'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      seviye: map['seviye'],
    );
  }

  // -------------------------------------------------
  // 🔹 Yardımcı constructor (sadece id + profil foto)
  // -------------------------------------------------

  /// Listeleme veya mesaj ekranlarında hafif kullanıcı modeli
  factory AppUser.onlyIdAndPhoto({
    required String userId,
    required String profilURL,
  }) {
    return AppUser(userId: userId, email: '', profilURL: profilURL);
  }

  // -------------------------------------------------
  // 🔹 Debug
  // -------------------------------------------------

  @override
  String toString() {
    return 'AppUser('
        'userId: $userId, '
        'email: $email, '
        'userName: $userName, '
        'profilURL: $profilURL, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt, '
        'seviye: $seviye'
        ')';
  }

  // -------------------------------------------------
  // 🔹 Private helper
  // -------------------------------------------------

  /// Kullanıcı adının sonuna eklenecek rastgele sayı üretir
  static String _randomSayiUret() {
    final int rastgeleSayi = Random().nextInt(999999);
    return rastgeleSayi.toString();
  }

  static String _generateUsernameFromEmail(String email) {
    if (email.contains('@')) {
      return email.substring(0, email.indexOf('@')) + _randomSayiUret();
    }
    return 'user_${_randomSayiUret()}';
  }
}
