import 'package:cloud_firestore/cloud_firestore.dart';

/// Konusma modeli, iki kullanıcı arasındaki sohbet özet bilgisini tutar.
/// Firestore'da konuşma listesi (chat list) ekranında kullanılmak üzere tasarlanmıştır.
class Konusma {

  /// Konuşmayı başlatan / konuşma sahibi olan kullanıcının userId bilgisi
  final String konusmaSahibi;

  /// Konuşma sahibinin mesajlaştığı karşı tarafın userId bilgisi
  final String kimleKonusuyor;

  /// Son mesajın görülüp görülmediğini tutar
  final bool goruldu;

  /// Konuşmanın oluşturulma tarihi (Firestore Timestamp)
  final Timestamp olusturulmaTarihi;

  /// Konuşmadaki son gönderilen mesaj
  final String sonYollananMesaj;

  /// Son mesajın görülme tarihi
  /// Mesaj görülmediyse null olabilir
  final Timestamp? gorulmeTarihi;

  // -------------------------------------------------
  // 🔹 Aşağıdaki alanlar SADECE UI için kullanılır
  // 🔹 Firestore'a yazılmaz
  // -------------------------------------------------

  /// Konuşulan kullanıcının kullanıcı adı
  String? konusulanUserName;

  /// Konuşulan kullanıcının profil fotoğrafı URL bilgisi
  String? konusulanUserProfilURL;

  /// Son mesajın okunma zamanı (UI tarafında kullanılır)
  DateTime? sonOkunmaZamani;

  /// "5 dk önce", "2 gün önce" gibi zaman farkı
  String? aradakiFark;

  /// Konusma constructor'ı
  Konusma({
    required this.konusmaSahibi,
    required this.kimleKonusuyor,
    required this.goruldu,
    required this.olusturulmaTarihi,
    required this.sonYollananMesaj,
    this.gorulmeTarihi,
  });

  /// Konusma nesnesini Firestore'a yazılabilir Map yapısına çevirir
  /// ❗ UI alanları özellikle eklenmez
  Map<String, dynamic> toMap() {
    return {
      'konusma_sahibi': konusmaSahibi,
      'kimle_konusuyor': kimleKonusuyor,
      'goruldu': goruldu,

      /// Server time kullanımı (en doğru yöntem)
      'olusturulma_tarihi': olusturulmaTarihi,

      'son_yollanan_mesaj': sonYollananMesaj,
      'gorulme_tarihi': gorulmeTarihi,
    };
  }

  /// Firestore'dan okunan Map yapısını Konusma nesnesine çevirir
  factory Konusma.fromMap(Map<String, dynamic> map) {
    final Timestamp? gorulmeTs = map['gorulme_tarihi'];

    return Konusma(
      konusmaSahibi: map['konusma_sahibi'],
      kimleKonusuyor: map['kimle_konusuyor'],
      goruldu: map['goruldu'] ?? false,
      olusturulmaTarihi: map['olusturulma_tarihi'],
      sonYollananMesaj: map['son_yollanan_mesaj'] ?? '',
      gorulmeTarihi: gorulmeTs,
    )
    /// Timestamp → DateTime dönüşümü
      ..sonOkunmaZamani = gorulmeTs?.toDate();
  }

  /// Debug ve loglama işlemleri için kullanılır
  @override
  String toString() {
    return 'Konusma('
        'konusmaSahibi: $konusmaSahibi, '
        'kimleKorusuyor: $kimleKonusuyor, '
        'goruldu: $goruldu, '
        'olusturulmaTarihi: $olusturulmaTarihi, '
        'sonYollananMesaj: $sonYollananMesaj, '
        'gorulmeTarihi: $gorulmeTarihi'
        ')';
  }
}
