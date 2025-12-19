import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/mesaj.dart';
import '../model/user.dart';

/// Firebase Cloud Messaging (FCM) üzerinden
/// kullanıcıya push notification göndermekten sorumlu servis
class BildirimGondermeServis {
  /// FCM endpoint
  static const String _fcmUrl =
      "https://fcm.googleapis.com/fcm/send";

  /// ⚠️ DİKKAT:
  /// Bu key kesinlikle client içinde tutulmamalı.
  /// Gerçek projede Cloud Functions / Backend kullanılmalı.
  static const String _firebaseServerKey =
      "BURAYA_KENDI_FIREBASE_SERVER_KEY_YAZ";

  /// Kullanıcıya push notification gönderir
  ///
  /// [gonderilecekMesaj] → gönderilen mesaj
  /// [gonderenUser] → mesajı atan kullanıcı
  /// [token] → alıcıya ait FCM token
  Future<bool> bildirimGonder(
      Mesaj gonderilecekMesaj,
      AppUser gonderenUser,
      String token,
      ) async {
    /// HTTP header ayarları
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Authorization": "key=$_firebaseServerKey",
    };

    /// FCM’ye gönderilecek JSON body
    final body = jsonEncode({
      "to": token,

      /// `data` kullanıyoruz çünkü
      /// uygulama arkaplanda & foreground’da yakalayabiliyoruz
      "data": {
        "message": gonderilecekMesaj.mesaj,
        "title": "${gonderenUser.userName} yeni mesaj gönderdi",
        "profilURL": gonderenUser.profilURL,
        "gonderenUserID": gonderenUser.userId,
      }
    });

    try {
      /// HTTP POST isteği
      final response = await http.post(
        Uri.parse(_fcmUrl),
        headers: headers,
        body: body,
      );

      /// Başarılı mı?
      if (response.statusCode == 200) {
        print("🔔 Bildirim başarıyla gönderildi");
        return true;
      } else {
        print("❌ Bildirim gönderilemedi");
        print("Status Code: ${response.statusCode}");
        print("Response: ${response.body}");
        return false;
      }
    } catch (e) {
      /// Network veya JSON hataları
      print("🔥 Bildirim hatası: $e");
      return false;
    }
  }
}
