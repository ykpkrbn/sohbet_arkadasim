import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/sohbet_page.dart';
import '../viewmodel/all_users_view_model.dart';
import '../viewmodel/chat_view_model.dart';
import '../viewmodel/user_model.dart';

class KullanicilarPage extends StatefulWidget {
  const KullanicilarPage({super.key});

  @override
  State<KullanicilarPage> createState() => _KullanicilarPageState();
}

class _KullanicilarPageState extends State<KullanicilarPage> {

  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_listeScrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// ----------------------------------------------------------
  /// UI
  /// ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kullanıcılar"),
      ),
      body: Consumer<AllUserViewModel>(
        builder: (context, model, _) {

          if (model.state == AllUserViewState.busy) {
            return const Center(child: CircularProgressIndicator());
          }

          if (model.kullanicilarListesi.isEmpty ||
              model.kullanicilarListesi.length == 1) {
            return _kullaniciYokUi();
          }

          return RefreshIndicator(
            onRefresh: model.refresh,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: model.hasMoreLoading
                  ? model.kullanicilarListesi.length + 1
                  : model.kullanicilarListesi.length,
              itemBuilder: (context, index) {

                if (model.hasMoreLoading &&
                    index == model.kullanicilarListesi.length) {
                  return _yeniElemanlarYukleniyorIndicator();
                }

                return _userListeElemaniOlustur(index);
              },
            ),
          );
        },
      ),
    );
  }

  /// ----------------------------------------------------------
  /// KULLANICI YOK UI
  /// ----------------------------------------------------------
  Widget _kullaniciYokUi() {
    final model = context.read<AllUserViewModel>();

    return RefreshIndicator(
      onRefresh: model.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 150,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.supervised_user_circle,
                  size: 120,
                ),
                SizedBox(height: 16),
                Text(
                  "Henüz kullanıcı yok",
                  style: TextStyle(fontSize: 28),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ----------------------------------------------------------
  /// USER LIST ITEM
  /// ----------------------------------------------------------
  Widget _userListeElemaniOlustur(int index) {
    final userModel = context.read<UserModel>();
    final tumUserModel = context.read<AllUserViewModel>();

    final user = tumUserModel.kullanicilarListesi[index];

    /// Kendimizi listede göstermiyoruz
    if (user.userId == userModel.user!.userId) {
      return const SizedBox.shrink();
    }

    final bool profilResmiVar =
        user.profilURL != null && user.profilURL!.isNotEmpty;

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => ChatViewModel(
                  currentUser: userModel.user!,
                  sohbetEdilenUser: user,
                ),
                child:  SohbetPage(),
              ),
            ),
          );
        },
        title: Text(user.userName),
        subtitle: Text(user.email),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.grey.withAlpha(40),

          /// Profil resmi varsa
          backgroundImage:
          profilResmiVar ? NetworkImage(user.profilURL?? '') : null,

          /// Yoksa default icon
          child: !profilResmiVar
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
      ),
    );
  }

  /// ----------------------------------------------------------
  /// LOADING INDICATOR
  /// ----------------------------------------------------------
  Widget _yeniElemanlarYukleniyorIndicator() {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  /// ----------------------------------------------------------
  /// PAGINATION
  /// ----------------------------------------------------------
  void _listeScrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      _dahaFazlaKullaniciGetir();
    }
  }

  Future<void> _dahaFazlaKullaniciGetir() async {
    if (_isLoading) return;

    _isLoading = true;
    await context.read<AllUserViewModel>().dahaFazlaUserGetir();
    _isLoading = false;
  }
}
