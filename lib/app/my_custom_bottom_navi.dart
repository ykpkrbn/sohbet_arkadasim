import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'tab_items.dart';

/// ------------------------------------------------------------
/// CUSTOM BOTTOM NAVIGATION (Cupertino Style)
/// ------------------------------------------------------------
///
/// - iOS tarzı bottom navigation kullanır
/// - Her tab için ayrı Navigator stack yönetir
/// - AdMob banner lifecycle burada yönetilir
///
class MyCustomBottomNavigation extends StatefulWidget {
  const MyCustomBottomNavigation({
    super.key,
    required this.currentTab,
    required this.onSelectedTab,
    required this.sayfaOlusturucu,
    required this.navigatorKeys,
  });

  /// Aktif olan tab
  final TabItem currentTab;

  /// Tab değiştiğinde dışarı haber verir
  final ValueChanged<TabItem> onSelectedTab;

  /// Her tab için gösterilecek sayfa
  final Map<TabItem, Widget> sayfaOlusturucu;

  /// Her tab için ayrı navigator key
  final Map<TabItem, GlobalKey<NavigatorState>> navigatorKeys;

  @override
  State<MyCustomBottomNavigation> createState() =>
      _MyCustomBottomNavigationState();
}

class _MyCustomBottomNavigationState extends State<MyCustomBottomNavigation> {


  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: TabItem.values.map(_navItemOlustur).toList(),

        /// Tab değişince dışarı bildiriyoruz
        onTap: (index) {
          widget.onSelectedTab(TabItem.values[index]);
        },
      ),

      /// Her tab için ayrı Navigator
      tabBuilder: (context, index) {
        final aktifTab = TabItem.values[index];

        return CupertinoTabView(
          navigatorKey: widget.navigatorKeys[aktifTab],
          builder: (context) {
            return widget.sayfaOlusturucu[aktifTab]!;
          },
        );
      },
    );
  }

  /// ----------------------------------------------------------
  /// Bottom navigation item builder
  /// ----------------------------------------------------------
  BottomNavigationBarItem _navItemOlustur(TabItem tabItem) {
    final tabData = TabItemData.tumTablar[tabItem]!;

    return BottomNavigationBarItem(
      icon: Icon(tabData.icon),
      label: tabData.title, // ❗ title DEPRECATED → label
    );
  }
}
