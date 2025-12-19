import 'dart:io';

import 'package:timeago/timeago.dart' as timeago;

import '../locator.dart';
import '../model/konusma.dart';
import '../model/mesaj.dart';
import '../model/user.dart';
import '../services/auth_base.dart';
import '../services/bildirim_gonderme_servis.dart';
import '../services/firebase_auth_service.dart';
import '../services/firebase_storage_service.dart';
import '../services/firestore_db_service.dart';

/// Uygulamanın hangi modda çalıştığını belirler
enum AppMode { DEBUG, RELEASE }

/// Auth + Firestore + Storage + Notification işlemlerinin
/// tamamını yöneten Repository sınıfı
class UserRepository implements AuthBase {
  /// Dependency Injection ile servisler
  final FirebaseAuthService _firebaseAuthService =
  locator<FirebaseAuthService>();

  final FirestoreDBService _firestoreDBService =
  locator<FirestoreDBService>();
  final FirebaseStorageService _firebaseStorageService =
  locator<FirebaseStorageService>();
  final BildirimGondermeServis _bildirimServis =
  locator<BildirimGondermeServis>();

  /// Çalışma modu
  AppMode appMode = AppMode.RELEASE;

  /// Pagination ve cache için tüm kullanıcı listesi
  final List<AppUser> tumKullaniciListesi = [];

  /// Push notification token cache
  final Map<String, String> kullaniciTokenCache = {};

  // ---------------------------------------------------------------------------
  // AUTH İŞLEMLERİ
  // ---------------------------------------------------------------------------

  @override
  Future<AppUser?> getCurrentUser() async {

    final user = await _firebaseAuthService.getCurrentUser();
    if (user == null) return null;

    return _firestoreDBService.readUser(user.userId);
  }

  @override
  Future<bool> signOut() async {
    return await _firebaseAuthService.signOut();
  }

  @override
  Future<AppUser?> singInAnonymously() async {
    return await _firebaseAuthService.singInAnonymously();
  }

  @override
  Future<AppUser?> signInWithGoogle() async {


    final user = await _firebaseAuthService.signInWithGoogle();
    return await _firebaseLoginSonrasiKaydet(user);
  }

  @override
  Future<AppUser?> signInWithFacebook() async {

    final user = await _firebaseAuthService.signInWithFacebook();
    return await _firebaseLoginSonrasiKaydet(user);
  }

  @override
  Future<AppUser?> createUserWithEmailandPassword(
      String email, String sifre) async {

    final user =
    await _firebaseAuthService.createUserWithEmailandPassword(
        email, sifre);

    if (user == null) return null;

    final sonuc = await _firestoreDBService.saveUser(user);
    return sonuc ? await _firestoreDBService.readUser(user.userId) : null;
  }

  @override
  Future<AppUser?> signInWithEmailandPassword(
      String email, String sifre) async {

    final user =
    await _firebaseAuthService.signInWithEmailandPassword(email, sifre);

    if (user == null) return null;
    return await _firestoreDBService.readUser(user.userId);
  }

  /// Firebase login sonrası kullanıcıyı DB’ye kaydeder
  Future<AppUser?> _firebaseLoginSonrasiKaydet(AppUser? user) async {
    if (user == null) return null;

    final kaydedildiMi = await _firestoreDBService.saveUser(user);
    if (!kaydedildiMi) {
      await _firebaseAuthService.signOut();
      return null;
    }

    return await _firestoreDBService.readUser(user.userId);
  }

  // ---------------------------------------------------------------------------
  // PROFİL İŞLEMLERİ
  // ---------------------------------------------------------------------------

  Future<bool> updateUserName(String userID, String yeniUserName) async {
    if (appMode == AppMode.DEBUG) return false;
    return _firestoreDBService.updateUserName(userID, yeniUserName);
  }

  Future<String> uploadFile(
      String userID, String fileType, File profilFoto) async {
    if (appMode == AppMode.DEBUG) return "fake_url";

    final url = await _firebaseStorageService.uploadFile(
        userID, fileType, profilFoto);

    await _firestoreDBService.updateProfilFoto(userID, url);
    return url;
  }

  // ---------------------------------------------------------------------------
  // MESAJLAŞMA
  // ---------------------------------------------------------------------------

  Stream<List<Mesaj>> getMessages(
      String currentUserID, String sohbetEdilenUserID) {
    if (appMode == AppMode.DEBUG) return const Stream.empty();

    return _firestoreDBService.getMessages(
        currentUserID, sohbetEdilenUserID);
  }

  Future<bool> saveMessage(
      Mesaj mesaj, AppUser currentUser) async {
    if (appMode == AppMode.DEBUG) return true;

    final kaydedildiMi =
    await _firestoreDBService.saveMessage(mesaj);

    if (!kaydedildiMi) return false;

    final token = await _getUserToken(mesaj.kime);
    if (token != null) {
      await _bildirimServis.bildirimGonder(
          mesaj, currentUser, token);
    }

    return true;
  }

  /// Token cache + DB fallback
  Future<String?> _getUserToken(String userID) async {
    if (kullaniciTokenCache.containsKey(userID)) {
      return kullaniciTokenCache[userID];
    }

    final token = await _firestoreDBService.tokenGetir(userID);

    if (token == null) return null;

    kullaniciTokenCache[userID] = token;
      return token;
  }

  // ---------------------------------------------------------------------------
  // KONUŞMALAR
  // ---------------------------------------------------------------------------

  Future<List<Konusma>> getAllConversations(String userID) async {
    if (appMode == AppMode.DEBUG) return [];

    final serverTime =
    await _firestoreDBService.saatiGoster(userID);

    final konusmalar =
    await _firestoreDBService.getAllConversations(userID);

    for (final konusma in konusmalar) {
      await _konusmaUserBilgisiDoldur(konusma);
      _timeAgoHesapla(konusma, serverTime);
    }

    return konusmalar;
  }

  Future<void> _konusmaUserBilgisiDoldur(Konusma konusma) async {
    final cachedUser = _listedeUserBul(konusma.kimleKonusuyor);

    if (cachedUser != null) {
      konusma.konusulanUserName = cachedUser.userName;
      konusma.konusulanUserProfilURL = cachedUser.profilURL;
      return;
    }

    final user =
    await _firestoreDBService.readUser(konusma.kimleKonusuyor);

    konusma.konusulanUserName = user.userName;
    konusma.konusulanUserProfilURL = user.profilURL;
  }

  AppUser? _listedeUserBul(String userID) {
    try {
      return tumKullaniciListesi
          .firstWhere((user) => user.userId == userID);
    } catch (_) {
      return null;
    }
  }

  void _timeAgoHesapla(Konusma konusma, DateTime serverTime) {
    timeago.setLocaleMessages("tr", timeago.TrMessages());

    final fark =
    serverTime.difference(konusma.olusturulmaTarihi.toDate());

    konusma.sonOkunmaZamani = serverTime;
    konusma.aradakiFark = timeago.format(
      serverTime.subtract(fark),
      locale: "tr",
    );
  }

  // ---------------------------------------------------------------------------
  // PAGINATION
  // ---------------------------------------------------------------------------

  Future<List<AppUser>> getUserwithPagination(
      AppUser? lastUser, int limit) async {
    if (appMode == AppMode.DEBUG) return [];

    final users = await _firestoreDBService.getUserwithPagination(
        lastUser, limit);

    tumKullaniciListesi.addAll(users);
    return users;
  }

  Future<List<Mesaj>> getMessageWithPagination(
      String currentUserID,
      String sohbetEdilenUserID,
      Mesaj? lastMessage,
      int limit) async {
    if (appMode == AppMode.DEBUG) return [];

    return _firestoreDBService.getMessagewithPagination(
        currentUserID,
        sohbetEdilenUserID,
        lastMessage,
        limit);
  }
}
