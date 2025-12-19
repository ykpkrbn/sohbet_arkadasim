import 'dart:async';
import 'package:flutter/material.dart';

import '../locator.dart';
import '../model/mesaj.dart';
import '../model/user.dart';
import '../repository/user_repository.dart';

enum ChatViewState { idle, loaded, busy }

class ChatViewModel with ChangeNotifier {
  /// ================================
  /// DEPENDENCIES
  /// ================================
  final UserRepository _userRepository = locator<UserRepository>();

  /// ================================
  /// USERS
  /// ================================
  final AppUser currentUser;
  final AppUser sohbetEdilenUser;

  /// ================================
  /// STATE
  /// ================================
  ChatViewState _state = ChatViewState.idle;
  ChatViewState get state => _state;

  set state(ChatViewState value) {
    _state = value;
    notifyListeners();
  }

  /// ================================
  /// MESSAGE LIST
  /// ================================
  static const int sayfaBasinaGonderiSayisi = 10;

  final List<Mesaj> _tumMesajlar = [];
  List<Mesaj> get mesajlarListesi => _tumMesajlar;

  Mesaj? _enSonGetirilenMesaj;
  Mesaj? _listeyeEklenenIlkMesaj;

  bool _hasMore = true;
  bool get hasMoreLoading => _hasMore;

  bool _isFetching = false;
  bool _listenerAttached = false;

  StreamSubscription<List<Mesaj>>? _streamSubscription;

  /// ================================
  /// CONSTRUCTOR
  /// ================================
  ChatViewModel({
    required this.currentUser,
    required this.sohbetEdilenUser,
  }) {
    _ilkMesajlariGetir();
  }

  /// ================================
  /// INITIAL LOAD
  /// ================================
  Future<void> _ilkMesajlariGetir() async {
    state = ChatViewState.busy;
    await _getMessageWithPagination();
    state = ChatViewState.loaded;
    _yeniMesajListenerAta();
  }

  /// ================================
  /// PAGINATION CORE
  /// ================================
  Future<void> _getMessageWithPagination() async {
    if (_isFetching || !_hasMore) return;
    _isFetching = true;

    if (_tumMesajlar.isNotEmpty) {
      _enSonGetirilenMesaj = _tumMesajlar.last;
    }

    final getirilenMesajlar =
    await _userRepository.getMessageWithPagination(
      currentUser.userId,
      sohbetEdilenUser.userId,
      _enSonGetirilenMesaj,
      sayfaBasinaGonderiSayisi,
    );

    if (getirilenMesajlar.isNotEmpty) {
      for (var mesaj in getirilenMesajlar) {
        mesaj.bendenMi = mesaj.kimden == currentUser.userId;
      }

      _tumMesajlar.addAll(getirilenMesajlar);
      _listeyeEklenenIlkMesaj ??= _tumMesajlar.first;
    }

    if (getirilenMesajlar.length < sayfaBasinaGonderiSayisi) {
      _hasMore = false;
    }

    _isFetching = false;
    notifyListeners();
  }

  /// ================================
  /// LOAD MORE (SCROLL)
  /// ================================
  Future<void> dahaFazlaMesajGetir() async {
    await _getMessageWithPagination();
  }

  /// ================================
  /// SAVE MESSAGE
  /// ================================
  Future<bool> saveMessage(
      Mesaj kaydedilecekMesaj,
      AppUser currentUser,
      ) async {
    return _userRepository.saveMessage(kaydedilecekMesaj, currentUser);
  }

  /// ================================
  /// REALTIME LISTENER
  /// ================================
  void _yeniMesajListenerAta() {
    if (_listenerAttached) return;
    _listenerAttached = true;

    _streamSubscription = _userRepository
        .getMessages(
      currentUser.userId,
      sohbetEdilenUser.userId,
    )
        .listen((anlikData) {
      if (anlikData.isEmpty) return;

      final yeniMesaj = anlikData.first;
      yeniMesaj.bendenMi =
          yeniMesaj.kimden == currentUser.userId;

      if (_listeyeEklenenIlkMesaj == null ||
          _listeyeEklenenIlkMesaj!.date.millisecondsSinceEpoch !=
              yeniMesaj.date.millisecondsSinceEpoch) {
        _tumMesajlar.insert(0, yeniMesaj);
        _listeyeEklenenIlkMesaj = yeniMesaj;
        notifyListeners();
      }
    });
  }

  /// ================================
  /// DISPOSE
  /// ================================
  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}
