import 'package:flutter/material.dart';
import 'package:sohbet_arkadasim/model/user.dart';
import '../locator.dart';
import '../repository/user_repository.dart';

enum AllUserViewState { idle, loaded, busy }

class AllUserViewModel with ChangeNotifier {
  /// ================================
  /// STATE
  /// ================================
  AllUserViewState _state = AllUserViewState.idle;
  AllUserViewState get state => _state;

  set state(AllUserViewState value) {
    _state = value;
    notifyListeners();
  }

  /// ================================
  /// DEPENDENCIES
  /// ================================
  final UserRepository _userRepository = locator<UserRepository>();

  /// ================================
  /// PAGINATION VARIABLES
  /// ================================
  static const int sayfaBasinaGonderiSayisi = 10;

  final List<AppUser> _tumKullanicilar = [];
  AppUser? _enSonGetirilenUser;
  bool _hasMore = true;
  bool _isFetching = false;

  List<AppUser> get kullanicilarListesi => _tumKullanicilar;
  bool get hasMoreLoading => _hasMore;

  /// ================================
  /// CONSTRUCTOR
  /// ================================
  AllUserViewModel() {
    _ilkKullanicilariGetir();
  }

  /// ================================
  /// INITIAL LOAD
  /// ================================
  Future<void> _ilkKullanicilariGetir() async {
    state = AllUserViewState.busy;
    await _getUserWithPagination();
    state = AllUserViewState.loaded;
  }

  /// ================================
  /// PAGINATION CORE
  /// ================================
  Future<void> _getUserWithPagination() async {
    if (_isFetching || !_hasMore) return;
    _isFetching = true;

    final yeniListe = await _userRepository.getUserwithPagination(
      _enSonGetirilenUser,
      sayfaBasinaGonderiSayisi,
    );

    if (yeniListe.isNotEmpty) {
      _enSonGetirilenUser = yeniListe.last;
      _tumKullanicilar.addAll(yeniListe);
    }

    if (yeniListe.length < sayfaBasinaGonderiSayisi) {
      _hasMore = false;
    }

    _isFetching = false;
    notifyListeners();
  }

  /// ================================
  /// LOAD MORE (SCROLL)
  /// ================================
  Future<void> dahaFazlaUserGetir() async {
    await _getUserWithPagination();
  }

  /// ================================
  /// REFRESH
  /// ================================
  Future<void> refresh() async {
    _hasMore = true;
    _enSonGetirilenUser = null;
    _tumKullanicilar.clear();

    state = AllUserViewState.busy;
    await _getUserWithPagination();
    state = AllUserViewState.loaded;
  }
}
