import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../model/user.dart';
import '../notification_handler.dart';
import '../viewmodel/all_users_view_model.dart';

import 'kullanicilar.dart';
import 'konusmalarim_page.dart';
import 'profil.dart';
import 'my_custom_bottom_navi.dart';
import 'tab_items.dart';

/// ------------------------------------------------------------
/// HOME PAGE
/// ------------------------------------------------------------
///
/// BottomNavigation içeren ana sayfa.
/// Her tab kendi Navigator stack’ine sahiptir.
///
class HomePage extends StatefulWidget {
  final AppUser user;

  const HomePage({
    super.key,
    required this.user,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  /// Firebase Messaging instance
  final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  /// Aktif tab
  TabItem _currentTab = TabItem.Kullanicilar;

  /// Her tab için ayrı navigator key
  final Map<TabItem, GlobalKey<NavigatorState>> _navigatorKeys = {
    TabItem.Kullanicilar: GlobalKey<NavigatorState>(),
    TabItem.Konusmalarim: GlobalKey<NavigatorState>(),
    TabItem.Profil: GlobalKey<NavigatorState>(),
  };

  /// ----------------------------------------------------------
  /// TAB SAYFALARI
  /// ----------------------------------------------------------
  Map<TabItem, Widget> _tumSayfalar() {
    return {
      TabItem.Kullanicilar: ChangeNotifierProvider(
        create: (_) => AllUserViewModel(),
        child:  KullanicilarPage(),
      ),
      TabItem.Konusmalarim:  KonusmalarimPage(),
      TabItem.Profil:  ProfilPage(),
    };
  }

  /// ----------------------------------------------------------
  /// INIT
  /// ----------------------------------------------------------
  @override
  void initState() {
    super.initState();

    /// Push Notification ayarları
    NotificationHandler().initialize(context);
  }

  /// ----------------------------------------------------------
  /// BACK BUTTON (ANDROID)
  /// ----------------------------------------------------------
  ///
  /// - Eğer aktif tab içinde geri gidilecek sayfa varsa → pop
  /// - Yoksa → uygulamadan çık
  ///
  void _handlePop(bool didPop) {
    if (didPop) return;

    final navigator =
    _navigatorKeys[_currentTab]!.currentState!;

    if (navigator.canPop()) {
      navigator.pop();
    } else {
      /// Stack boşsa sistem geri davranışına izin ver
      Navigator.of(context).maybePop();
    }
  }

  /// ----------------------------------------------------------
  /// TAB SEÇİMİ
  /// ----------------------------------------------------------
  void _onTabSelected(TabItem secilenTab) {
    if (secilenTab == _currentTab) {
      /// Aynı tab tekrar seçildiyse → root’a dön
      _navigatorKeys[secilenTab]!
          .currentState!
          .popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _currentTab = secilenTab;
      });
    }
  }

  /// ----------------------------------------------------------
  /// UI
  /// ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // kontrol tamamen bizde
      onPopInvoked: _handlePop,
      child: MyCustomBottomNavigation(
        currentTab: _currentTab,
        sayfaOlusturucu: _tumSayfalar(),
        navigatorKeys: _navigatorKeys,
        onSelectedTab: _onTabSelected,
      ),
    );
  }
}
