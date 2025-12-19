import 'package:flutter/material.dart';

/// ------------------------------------------------------------
/// TAB ITEM ENUM
/// ------------------------------------------------------------
///
/// BottomNavigation'da kullanılacak tab tipleri
///
enum TabItem {
  Kullanicilar,
  Konusmalarim,
  Profil,
}

/// ------------------------------------------------------------
/// TAB ITEM DATA
/// ------------------------------------------------------------
///
/// Her tab için:
/// - Başlık
/// - Icon
///
class TabItemData {
  final String title;
  final IconData icon;

  const TabItemData({
    required this.title,
    required this.icon,
  });

  /// Tüm tabların sabit datası
  static const Map<TabItem, TabItemData> tumTablar = {
    TabItem.Kullanicilar: TabItemData(
      title: "Kullanıcılar",
      icon: Icons.supervised_user_circle,
    ),
    TabItem.Konusmalarim: TabItemData(
      title: "Konuşmalarım",
      icon: Icons.chat,
    ),
    TabItem.Profil: TabItemData(
      title: "Profil",
      icon: Icons.person,
    ),
  };
}
