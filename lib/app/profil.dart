import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../common_widget/platform_duyarli_alert_dialog.dart';
import '../common_widget/social_log_in_button.dart';
import '../viewmodel/user_model.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late TextEditingController _controllerUserName;
  File? _profilFoto;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _controllerUserName = TextEditingController();

  }

  @override
  void dispose() {
    _controllerUserName.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // FOTO SEÇİMİ
  // ----------------------------------------------------------

  Future<void> _kameradanFotoCek() async {
    final XFile? secilenResim =
    await _imagePicker.pickImage(source: ImageSource.camera);

    if (secilenResim != null) {
      setState(() {
        _profilFoto = File(secilenResim.path);
      });
    }

    Navigator.of(context).pop();
  }

  Future<void> _galeridenResimSec() async {
    final XFile? secilenResim =
    await _imagePicker.pickImage(source: ImageSource.gallery);

    if (secilenResim != null) {
      setState(() {
        _profilFoto = File(secilenResim.path);
      });
    }

    Navigator.of(context).pop();
  }

  // ----------------------------------------------------------
  // UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final userModel = Provider.of<UserModel>(context);

    /// Controller sadece ilk build’de set edilir
    _controllerUserName.text =
    _controllerUserName.text.isEmpty ? userModel.user!.userName : _controllerUserName.text;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil"),
        actions: [
          TextButton(
            onPressed: () => _cikisIcinOnayIste(context),
            child: const Text(
              "Çıkış",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),

            /// PROFİL FOTO
            GestureDetector(
              onTap: _fotoSecimBottomSheet,
              child: CircleAvatar(
                radius: 75,
                backgroundColor: Colors.grey.withAlpha(40),

                /// Önce local seçilen foto
                backgroundImage: _profilFoto != null
                    ? FileImage(_profilFoto!)
                    : (userModel.user!.profilURL != null &&
                    userModel.user!.profilURL!.isNotEmpty
                    ? NetworkImage(userModel.user!.profilURL!)
                    : null) as ImageProvider?,

                /// Foto yoksa default icon
                child: (_profilFoto == null &&
                    (userModel.user!.profilURL == null ||
                        userModel.user!.profilURL!.isEmpty))
                    ? const Icon(Icons.person, size: 60)
                    : null,
              ),
            ),

            const SizedBox(height: 24),

            /// EMAIL
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                initialValue: userModel.user!.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            /// USERNAME
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                controller: _controllerUserName,
                decoration: const InputDecoration(
                  labelText: "Kullanıcı Adı",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            /// KAYDET
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SocialLoginButton(
                buttonText: "Değişiklikleri Kaydet",
                onPressed: () {
                  _userNameGuncelle(context);
                  _profilFotoGuncelle(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // BOTTOM SHEET
  // ----------------------------------------------------------

  void _fotoSecimBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SizedBox(
        height: 160,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text("Kameradan Çek"),
              onTap: _kameradanFotoCek,
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Galeriden Seç"),
              onTap: _galeridenResimSec,
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // ÇIKIŞ
  // ----------------------------------------------------------

  Future<void> _cikisIcinOnayIste(BuildContext context) async {
    final bool sonuc = await PlatformAdaptiveAlertDialog(
      title: "Emin misiniz?",
      content: "Çıkmak istediğinizden emin misiniz?",
      primaryButtonText: "Evet",
      cancelButtonText: "Vazgeç",
    ).show(context);

    if (sonuc) {
      Provider.of<UserModel>(context, listen: false).signOut();
    }
  }


  // ----------------------------------------------------------
  // UPDATE İŞLEMLERİ
  // ----------------------------------------------------------

  Future<void> _userNameGuncelle(BuildContext context) async {
    final userModel = Provider.of<UserModel>(context, listen: false);

    if (userModel.user!.userName != _controllerUserName.text) {
      final sonuc = await userModel.updateUserName(
        userModel.user!.userId,
        _controllerUserName.text,
      );

      PlatformAdaptiveAlertDialog(
        title: "Emin misiniz?",
        content: "Çıkmak istediğinizden emin misiniz?",
        primaryButtonText: "Evet",
        cancelButtonText: "Vazgeç",
      ).show(context);

    }
  }

  Future<void> _profilFotoGuncelle(BuildContext context) async {
    if (_profilFoto == null) return;

    final userModel = Provider.of<UserModel>(context, listen: false);

    await userModel.uploadFile(
      userModel.user!.userId,
      "profil_foto",
      _profilFoto!,
    );

    PlatformAdaptiveAlertDialog(
      title: "Emin misiniz?",
      content: "Çıkmak istediğinizden emin misiniz?",
      primaryButtonText: "Evet",
      cancelButtonText: "Vazgeç",
    ).show(context);
  }
}
