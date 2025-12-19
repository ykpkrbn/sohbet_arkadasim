import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/sohbet_page.dart';
import '../model/konusma.dart';
import '../model/user.dart';
import '../viewmodel/chat_view_model.dart';
import '../viewmodel/user_model.dart';

/// ------------------------------------------------------------
/// KONUŞMALARIM PAGE
/// ------------------------------------------------------------
///
/// Kullanıcının yaptığı tüm konuşmaları listeler.
/// Ayrıca ödüllü reklam (RewardedAd) gösterimi içerir.
///
class KonusmalarimPage extends StatefulWidget {
  const KonusmalarimPage({super.key});

  @override
  State<KonusmalarimPage> createState() => _KonusmalarimPageState();
}

class _KonusmalarimPageState extends State<KonusmalarimPage> {


  /// ----------------------------------------------------------
  /// UI
  /// ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final userModel = Provider.of<UserModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Konuşmalarım"),
      ),
      body: FutureBuilder<List<Konusma>>(
        future: userModel.getAllConversations(
          userModel.user!.userId,
        ),
        builder: (context, snapshot) {

          /// Loading
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final tumKonusmalar = snapshot.data!;

          /// Konuşma varsa
          if (tumKonusmalar.isNotEmpty) {
            return RefreshIndicator(
              onRefresh: _konusmalarimListesiniYenile,
              child: ListView.builder(
                itemCount: tumKonusmalar.length,
                itemBuilder: (context, index) {
                  final konusma = tumKonusmalar[index];

                  return ListTile(
                    onTap: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (_) => ChatViewModel(
                              currentUser: userModel.user!,
                              sohbetEdilenUser: AppUser.onlyIdAndPhoto(
                                userId:konusma.kimleKonusuyor,
                                profilURL: _profilURLVeyaBos(konusma),
                              ),
                            ),
                            child: SohbetPage(),
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey.withAlpha(40),

                      backgroundImage: (konusma.konusulanUserProfilURL != null &&
                          konusma.konusulanUserProfilURL!.isNotEmpty)
                          ? NetworkImage(konusma.konusulanUserProfilURL!)
                          : null,

                      child: (konusma.konusulanUserProfilURL == null ||
                          konusma.konusulanUserProfilURL!.isEmpty)
                          ? const Icon(
                        Icons.person,
                        color: Colors.grey,
                      )
                          : null,
                    ),


                    title: Text(konusma.sonYollananMesaj),
                    subtitle: Text(
                      "${konusma.konusulanUserName} • ${konusma.aradakiFark}",
                    ),
                  );
                },
              ),
            );
          }

          /// Konuşma yoksa
          return RefreshIndicator(
            onRefresh: _konusmalarimListesiniYenile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height - 150,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.chat,
                        size: 120,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Henüz konuşma yapılmamış",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// ----------------------------------------------------------
  /// REFRESH
  /// ----------------------------------------------------------
  Future<void> _konusmalarimListesiniYenile() async {
    setState(() {});
    await Future.delayed(const Duration(seconds: 1));
  }

  String _profilURLVeyaBos(Konusma konusma) {
    return (konusma.konusulanUserProfilURL != null &&
        konusma.konusulanUserProfilURL!.isNotEmpty)
        ? konusma.konusulanUserProfilURL!
        : '';
  }

}
