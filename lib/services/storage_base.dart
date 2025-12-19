import 'dart:io';

/// Storage işlemleri için soyut sınıf
///
/// Firebase Storage, Local Storage vb.
/// servislerin ortak kontratıdır.
abstract class StorageBase {

  /// Dosya yükleme metodu
  ///
  /// [userID]      → Dosyanın ait olduğu kullanıcı
  /// [fileType]    → Dosya türü (profil_foto, chat_image vb.)
  /// [yuklenecekDosya] → Yüklenecek File nesnesi
  ///
  /// Geriye:
  /// - Başarılıysa dosyanın **download URL**'ini döner
  /// - Hata fırlarsa exception propagate edilir
  Future<String> uploadFile(
      String userID,
      String fileType,
      File yuklenecekDosya,
      );
}
