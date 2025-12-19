import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../model/mesaj.dart';
import '../viewmodel/chat_view_model.dart';

/// ------------------------------------------------------------
/// SOHBET PAGE
/// ------------------------------------------------------------
///
/// İki kullanıcı arasındaki mesajlaşma ekranı.
/// - Mesaj listesi (pagination destekli)
/// - Yeni mesaj gönderme
/// - Profil foto yoksa default avatar
///
class SohbetPage extends StatefulWidget {
  const SohbetPage({super.key});

  @override
  State<SohbetPage> createState() => _SohbetPageState();
}

class _SohbetPageState extends State<SohbetPage> {
  /// Mesaj input controller
  final TextEditingController _mesajController = TextEditingController();

  /// Liste scroll controller (eski mesajları çekmek için)
  final ScrollController _scrollController = ScrollController();

  /// Pagination loading flag
  bool _isLoading = false;

  // ----------------------------------------------------------
  // INIT
  // ----------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _mesajController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final chatModel = Provider.of<ChatViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sohbet"),
      ),
      body: chatModel.state == ChatViewState.busy
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildMesajListesi(),
          _buildYeniMesajGir(),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // MESAJ LİSTESİ
  // ----------------------------------------------------------

  Widget _buildMesajListesi() {
    return Consumer<ChatViewModel>(
      builder: (context, chatModel, _) {
        return Expanded(
          child: ListView.builder(
            controller: _scrollController,
            reverse: true,
            itemCount: chatModel.hasMoreLoading
                ? chatModel.mesajlarListesi.length + 1
                : chatModel.mesajlarListesi.length,
            itemBuilder: (context, index) {
              if (chatModel.hasMoreLoading &&
                  index == chatModel.mesajlarListesi.length) {
                return _yukleniyorIndicator();
              }

              final mesaj = chatModel.mesajlarListesi[index];
              return _konusmaBalonuOlustur(mesaj);
            },
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------
  // YENİ MESAJ GİRİŞ
  // ----------------------------------------------------------

  Widget _buildYeniMesajGir() {
    final chatModel = Provider.of<ChatViewModel>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Row(
        children: [
          /// Text input
          Expanded(
            child: TextField(
              controller: _mesajController,
              decoration: InputDecoration(
                hintText: "Mesajınızı yazın",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// Send button
          IconButton(
            icon: const Icon(Icons.send, size: 28),
            onPressed: () async {
              final mesajText = _mesajController.text.trim();
              if (mesajText.isEmpty) return;

              final mesaj = Mesaj(
                kimden: chatModel.currentUser.userId,
                kime: chatModel.sohbetEdilenUser.userId,
                bendenMi: true,
                konusmaSahibi: chatModel.currentUser.userId,
                mesaj: mesajText, date: Timestamp.now(),
              );

              final sonuc =
              await chatModel.saveMessage(mesaj, chatModel.currentUser);

              if (sonuc) {
                _mesajController.clear();
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // MESAJ BALONU
  // ----------------------------------------------------------

  Widget _konusmaBalonuOlustur(Mesaj mesaj) {
    final chatModel = Provider.of<ChatViewModel>(context, listen: false);
    final saatDakika = _saatDakikaGoster(mesaj.date);

    /// BENİM MESAJIM
    if (mesaj.bendenMi) {
      return Align(
        alignment: Alignment.centerRight,
        child: _balon(
          mesaj.mesaj,
          saatDakika,
          color: Theme.of(context).primaryColor,
          textColor: Colors.white,
        ),
      );
    }

    /// KARŞI TARAF
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// PROFİL FOTO (NULL SAFE)
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey.withAlpha(40),
            backgroundImage:
            chatModel.sohbetEdilenUser.profilURL != null &&
                chatModel.sohbetEdilenUser.profilURL!.isNotEmpty
                ? NetworkImage(chatModel.sohbetEdilenUser.profilURL!)
                : null,
            child: chatModel.sohbetEdilenUser.profilURL == null ||
                chatModel.sohbetEdilenUser.profilURL!.isEmpty
                ? const Icon(Icons.person, size: 18)
                : null,
          ),
          const SizedBox(width: 6),
          _balon(mesaj.mesaj, saatDakika, color: Colors.blue.shade100),
        ],
      ),
    );
  }

  /// Ortak balon widget
  Widget _balon(String mesaj, String saat,
      {required Color color, Color textColor = Colors.black}) {
    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(mesaj, style: TextStyle(color: textColor)),
          const SizedBox(height: 4),
          Text(
            saat,
            style: const TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // TIME FORMAT
  // ----------------------------------------------------------

  String _saatDakikaGoster(Timestamp? date) {
    if (date == null) return "";
    return DateFormat.Hm().format(date.toDate());
  }

  // ----------------------------------------------------------
  // PAGINATION
  // ----------------------------------------------------------

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent &&
        !_isLoading) {
      eskiMesajlariGetir();
    }
  }

  Future<void> eskiMesajlariGetir() async {
    final chatModel = Provider.of<ChatViewModel>(context, listen: false);
    _isLoading = true;
    await chatModel.dahaFazlaMesajGetir();
    _isLoading = false;
  }

  Widget _yukleniyorIndicator() {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
