import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'storage_base.dart';

/// Firebase Storage işlemlerini yöneten servis
///
/// Profil fotoğrafı vb. dosyaları Firebase Storage'a yükler
class FirebaseStorageService implements StorageBase {

  /// Firebase Storage instance
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Dosya yükleme metodu
  ///
  /// [userID]      → Kullanıcının id'si
  /// [fileType]    → Klasör tipi (profil, mesaj, vs.)
  /// [yuklenecekDosya] → Yüklenecek File
  @override
  Future<String> uploadFile(
      String userID,
      String fileType,
      File yuklenecekDosya,
      ) async {
    try {
      /// 🔹 Dosya uzantısını koru (png, jpg vs.)
      final fileExtension = yuklenecekDosya.path.split('.').last;

      /// 🔹 Benzersiz dosya adı (overwrite önlenir)
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

      /// 🔹 Storage path
      /// users/{userID}/{fileType}/{fileName}
      final Reference ref = _storage
          .ref()
          .child(userID)
          .child(fileType)
          .child(fileName);

      /// 🔹 Upload işlemi
      final UploadTask uploadTask = ref.putFile(yuklenecekDosya);

      /// 🔹 Upload tamamlanmasını bekle
      final TaskSnapshot snapshot = await uploadTask;

      /// 🔹 Download URL al
      final String downloadURL = await snapshot.ref.getDownloadURL();

      return downloadURL;
    } catch (e) {
      print("🔥 Firebase Storage upload hata: $e");
      rethrow;
    }
  }
}
