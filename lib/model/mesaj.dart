import 'package:cloud_firestore/cloud_firestore.dart';

/// Mesaj modeli, iki kullanıcı arasındaki tek bir mesajı temsil eder.
/// Firestore'da mesaj koleksiyonunda saklanmak üzere tasarlanmıştır.
class Mesaj {

  /// Mesajı gönderen kullanıcının userId bilgisi
  final String kimden;

  /// Mesajın gönderildiği kullanıcının userId bilgisi
  final String kime;

  /// Mesajın giriş yapan kullanıcıya ait olup olmadığını belirtir
  /// true  -> mesaj bana ait
  /// false -> karşı taraftan gelen mesaj
  final bool bendenMi;

  /// Gönderilen mesajın metin içeriği
  final String mesaj;

  /// Konuşmanın sahibi olan kullanıcının userId bilgisi
  /// Konuşma listesi oluştururken filtreleme için kullanılır
  final String konusmaSahibi;

  /// Mesajın gönderilme tarihi
  /// Firestore Timestamp formatında tutulur
  final Timestamp date;

  // -------------------------------------------------
  // 🔹 Aşağıdaki alanlar SADECE UI için kullanılır
  // 🔹 Firestore'a yazılmaz
  // -------------------------------------------------

  /// Timestamp -> DateTime dönüşümü sonrası kullanılan alan
  DateTime? mesajTarihi;

  /// Mesajın saat bilgisinin UI'da gösterilecek hali
  /// Örn: "14:32"
  String? saatBilgisi;

  /// Mesaj constructor'ı
  Mesaj({
    required this.kimden,
    required this.kime,
    required this.bendenMi,
    required this.mesaj,
    required this.konusmaSahibi,
    required this.date,
  });

  /// Mesaj nesnesini Firestore'a yazılabilir Map yapısına çevirir
  /// ❗ UI alanları özellikle eklenmez
  Map<String, dynamic> toMap() {
    return {
      'kimden': kimden,
      'kime': kime,
      'bendenMi': bendenMi,
      'mesaj': mesaj,
      'konusmaSahibi': konusmaSahibi,

      /// Server time kullanımı (mesaj sıralaması için en doğru yöntem)
      'date': date,
    };
  }

  /// Firestore'dan okunan Map yapısını Mesaj nesnesine çevirir
  factory Mesaj.fromMap(Map<String, dynamic> map) {
    final Timestamp timestamp = map['date'];

    return Mesaj(
      kimden: map['kimden'],
      kime: map['kime'],
      bendenMi: map['bendenMi'] ?? false,
      mesaj: map['mesaj'] ?? '',
      konusmaSahibi: map['konusmaSahibi'],
      date: timestamp,
    )
    /// Timestamp -> DateTime dönüşümü
      ..mesajTarihi = timestamp.toDate();
  }

  /// Debug ve loglama işlemleri için kullanılır
  /// Mesaj nesnesinin okunabilir string çıktısını verir
  @override
  String toString() {
    return 'Mesaj('
        'kimden: $kimden, '
        'kime: $kime, '
        'bendenMi: $bendenMi, '
        'mesaj: $mesaj, '
        'konusmaSahibi: $konusmaSahibi, '
        'date: $date'
        ')';
  }
}
