import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/konusma.dart';
import '../model/mesaj.dart';
import '../model/user.dart';
import 'database_base.dart';

/// Firestore database işlemlerini yöneten servis
class FirestoreDBService implements DBBase {

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /* -------------------------------------------------- */
  /* USER */
  /* -------------------------------------------------- */

  Future<bool> saveUser(AppUser user) async {
    final docRef = _db.collection("users").doc(user.userId);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set(user.toMap());
    }

    return true;
  }

  Future<AppUser> readUser(String userID) async {
    final doc =
    await _db.collection("users").doc(userID).get();

    return AppUser.fromMap(doc.data()!);
  }

  Future<bool> updateUserName(
      String userID,
      String yeniUserName,
      ) async {

    final query = await _db
        .collection("users")
        .where("userName", isEqualTo: yeniUserName)
        .get();

    if (query.docs.isNotEmpty) return false;

    await _db
        .collection("users")
        .doc(userID)
        .update({"userName": yeniUserName});

    return true;
  }

  Future<bool> updateProfilFoto(
      String userID,
      String profilFotoURL,
      ) async {

    await _db
        .collection("users")
        .doc(userID)
        .update({"profilURL": profilFotoURL});

    return true;
  }

  /* -------------------------------------------------- */
  /* KONUSMALAR */
  /* -------------------------------------------------- */

  Future<List<Konusma>> getAllConversations(String userID) async {
    final querySnapshot = await _db
        .collection("konusmalar")
        .where("konusma_sahibi", isEqualTo: userID)
        .orderBy("olusturulma_tarihi", descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Konusma.fromMap(doc.data()))
        .toList();
  }

  /* -------------------------------------------------- */
  /* MESAJ STREAM */
  /* -------------------------------------------------- */

  Stream<List<Mesaj>> getMessages(
      String currentUserID,
      String sohbetEdilenUserID,
      ) {

    return _db
        .collection("konusmalar")
        .doc("$currentUserID--$sohbetEdilenUserID")
        .collection("mesajlar")
        .where("konusmaSahibi", isEqualTo: currentUserID)
        .orderBy("date", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => Mesaj.fromMap(doc.data()))
          .toList(),
    );
  }

  /* -------------------------------------------------- */
  /* MESAJ KAYDET */
  /* -------------------------------------------------- */

  Future<bool> saveMessage(Mesaj mesaj) async {
    final mesajID = _db.collection("konusmalar").doc().id;

    final myDocID = "${mesaj.kimden}--${mesaj.kime}";
    final receiverDocID = "${mesaj.kime}--${mesaj.kimden}";

    final mesajMap = mesaj.toMap();

    /// 🔹 Gönderen
    await _db
        .collection("konusmalar")
        .doc(myDocID)
        .collection("mesajlar")
        .doc(mesajID)
        .set(mesajMap);

    await _db.collection("konusmalar").doc(myDocID).set({
      "konusma_sahibi": mesaj.kimden,
      "kimle_konusuyor": mesaj.kime,
      "son_yollanan_mesaj": mesaj.mesaj,
      "konusma_goruldu": true,
      "olusturulma_tarihi": FieldValue.serverTimestamp(),
    });

    /// 🔹 Alıcı
    mesajMap["bendenMi"] = false;
    mesajMap["konusmaSahibi"] = mesaj.kime;

    await _db
        .collection("konusmalar")
        .doc(receiverDocID)
        .collection("mesajlar")
        .doc(mesajID)
        .set(mesajMap);

    await _db.collection("konusmalar").doc(receiverDocID).set({
      "konusma_sahibi": mesaj.kime,
      "kimle_konusuyor": mesaj.kimden,
      "son_yollanan_mesaj": mesaj.mesaj,
      "konusma_goruldu": false,
      "olusturulma_tarihi": FieldValue.serverTimestamp(),
    });

    return true;
  }

  /* -------------------------------------------------- */
  /* SERVER TIME */
  /* -------------------------------------------------- */

  Future<DateTime> saatiGoster(String userID) async {
    final ref = _db.collection("server").doc(userID);

    await ref.set({"saat": FieldValue.serverTimestamp()});

    final doc = await ref.get();
    final Timestamp timestamp = doc.data()!["saat"];

    return timestamp.toDate();
  }

  /* -------------------------------------------------- */
  /* PAGINATION */
  /* -------------------------------------------------- */

  Future<List<AppUser>> getUserwithPagination(
      AppUser? enSonUser,
      int limit,
      ) async {

    Query query = _db.collection("users").orderBy("userName");

    if (enSonUser != null) {
      query = query.startAfter([enSonUser.userName]);
    }

    final snapshot = await query.limit(limit).get();

    return snapshot.docs
        .map((doc) => AppUser.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<List<Mesaj>> getMessagewithPagination(
      String currentUserID,
      String sohbetEdilenUserID,
      Mesaj? enSonMesaj,
      int limit,
      ) async {

    Query query = _db
        .collection("konusmalar")
        .doc("$currentUserID--$sohbetEdilenUserID")
        .collection("mesajlar")
        .where("konusmaSahibi", isEqualTo: currentUserID)
        .orderBy("date", descending: true);

    if (enSonMesaj != null) {
      query = query.startAfter([enSonMesaj.date]);
    }

    final snapshot = await query.limit(limit).get();

    return snapshot.docs
        .map((doc) => Mesaj.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  /* -------------------------------------------------- */
  /* TOKEN */
  /* -------------------------------------------------- */

  Future<String?> tokenGetir(String userID) async {
    final doc = await _db.collection("tokens").doc(userID).get();

    if (!doc.exists) return null;

    return doc.data()!["token"];
  }
}
