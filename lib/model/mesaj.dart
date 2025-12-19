import 'package:cloud_firestore/cloud_firestore.dart';

class Mesaj {
  /// Firestore alanları
  final String kimden;
  final String kime;
  final String mesaj;
  final String konusmaSahibi;
  final Timestamp date;

  // --------------------------------
  // UI için (Firestore’a yazılmaz)
  // --------------------------------
  bool bendenMi; // 🔥 final DEĞİL
  DateTime? mesajTarihi;
  String? saatBilgisi;

  Mesaj({
    required this.kimden,
    required this.kime,
    required this.mesaj,
    required this.konusmaSahibi,
    required this.date,
    this.bendenMi = false,
  });

  /// Firestore'a yazılırken
  Map<String, dynamic> toMap() {
    return {
      'kimden': kimden,
      'kime': kime,
      'mesaj': mesaj,
      'konusmaSahibi': konusmaSahibi,
      'date': date,
    };
  }

  /// Firestore'dan okurken
  factory Mesaj.fromMap(Map<String, dynamic> map) {
    final Timestamp timestamp = map['date'];

    return Mesaj(
      kimden: map['kimden'],
      kime: map['kime'],
      mesaj: map['mesaj'] ?? '',
      konusmaSahibi: map['konusmaSahibi'],
      date: timestamp,
    )..mesajTarihi = timestamp.toDate();
  }

  @override
  String toString() {
    return 'Mesaj('
        'kimden: $kimden, '
        'kime: $kime, '
        'bendenMi: $bendenMi, '
        'mesaj: $mesaj, '
        'date: $date'
        ')';
  }
}
