/// ------------------------------------------------------------
/// HATALAR
/// ------------------------------------------------------------
///
/// Firebase / platform tarafından dönen hata kodlarını
/// kullanıcıya anlaşılır metinlere çevirir.
///
class Hatalar {

  /// Firebase hata koduna göre mesaj döndürür
  static String goster(String hataKodu) {
    switch (hataKodu) {

    // ------------------------------------------------------
    // AUTH - EMAIL
    // ------------------------------------------------------
      case 'email-already-in-use':
        return "Bu e-posta adresi zaten kullanımda. Lütfen farklı bir e-posta deneyin.";

      case 'invalid-email':
        return "Geçersiz e-posta adresi girdiniz.";

      case 'user-not-found':
        return "Bu kullanıcı sistemde bulunamadı. Önce kayıt olmalısınız.";

    // ------------------------------------------------------
    // AUTH - PASSWORD
    // ------------------------------------------------------
      case 'wrong-password':
        return "E-posta veya şifre hatalı.";

      case 'weak-password':
        return "Şifreniz çok zayıf. En az 6 karakter olmalıdır.";

    // ------------------------------------------------------
    // AUTH - PROVIDER
    // ------------------------------------------------------
      case 'account-exists-with-different-credential':
        return "Bu e-posta adresi başka bir giriş yöntemiyle kayıtlı. Lütfen o yöntemle giriş yapın.";

    // ------------------------------------------------------
    // RATE LIMIT
    // ------------------------------------------------------
      case 'too-many-requests':
        return "Çok fazla deneme yaptınız. Lütfen biraz bekleyip tekrar deneyin.";

    // ------------------------------------------------------
    // NETWORK
    // ------------------------------------------------------
      case 'network-request-failed':
        return "İnternet bağlantınızı kontrol edin.";

    // ------------------------------------------------------
    // DEFAULT
    // ------------------------------------------------------
      default:
        return "Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.";
    }
  }
}
