import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// Ortak widgetlar
import '../../common_widget/social_log_in_button.dart';
import '../../common_widget/platform_duyarli_alert_dialog.dart';

// Model & ViewModel
import '../../model/user.dart';
import '../../viewmodel/user_model.dart';

// Hata dönüşümleri
import '../hata_exception.dart';

/// ------------------------------------------------------------
/// FORM TÜRÜ
/// ------------------------------------------------------------
///
/// Login  → Giriş
/// Register → Kayıt
///
enum FormType { login, register }

class EmailveSifreLoginPage extends StatefulWidget {
  const EmailveSifreLoginPage({super.key});

  @override
  State<EmailveSifreLoginPage> createState() =>
      _EmailveSifreLoginPageState();
}

class _EmailveSifreLoginPageState
    extends State<EmailveSifreLoginPage> {

  /// Form kontrolü
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Kullanıcıdan alınan değerler
  String? _email;
  String? _sifre;

  /// Mevcut form tipi
  FormType _formType = FormType.login;

  // ----------------------------------------------------------
  // FORM SUBMIT
  // ----------------------------------------------------------
  Future<void> _formSubmit(BuildContext context) async {
    final userModel = context.read<UserModel>();

    /// Form geçerli mi?
    if (!_formKey.currentState!.validate()) return;

    /// Form alanlarını kaydet
    _formKey.currentState!.save();

    try {
      if (_formType == FormType.login) {
        /// EMAIL & ŞİFRE GİRİŞ
        AppUser? user =
        await userModel.signInWithEmailandPassword(
          _email!,
          _sifre!,
        );

        if (user != null) {
          debugPrint("Email ile giriş başarılı: ${user.userId}");
        }
      } else {
        /// EMAIL & ŞİFRE KAYIT
        AppUser? user =
        await userModel.createUserWithEmailandPassword(
          _email!,
          _sifre!,
        );

        if (user != null) {
          debugPrint("Kayıt başarılı: ${user.userId}");
        }
      }
    } on PlatformException catch (e) {
      /// Firebase / platform hatası
      PlatformAdaptiveAlertDialog(
        title: "Hata",
        content: Hatalar.goster(e.code),
        primaryButtonText: "Tamam",
      ).show(context);
    }
  }

  // ----------------------------------------------------------
  // LOGIN <-> REGISTER GEÇİŞİ
  // ----------------------------------------------------------
  void _formDegistir() {
    setState(() {
      _formType =
      _formType == FormType.login
          ? FormType.register
          : FormType.login;
    });
  }

  // ----------------------------------------------------------
  // UI
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {

    final userModel = context.watch<UserModel>();
    final bool yukleniyorMu =
        userModel.state == ViewState.busy;

    /// Kullanıcı giriş yaptıysa geri dön
    if (userModel.user != null) {
      Future.microtask(() {
        Navigator.of(context).pop();
      });
    }

    /// Dinamik metinler
    final String buttonText =
    _formType == FormType.login
        ? "Giriş Yap"
        : "Kayıt Ol";

    final String linkText =
    _formType == FormType.login
        ? "Hesabın yok mu? Kayıt ol"
        : "Hesabın var mı? Giriş yap";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Email & Şifre"),
      ),
      body: yukleniyorMu
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,
            children: [

              /// EMAIL
              TextFormField(
                keyboardType:
                TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.email),
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty
                    ? "Email boş olamaz"
                    : null,
                onSaved: (value) =>
                _email = value,
              ),

              const SizedBox(height: 12),

              /// ŞİFRE
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.lock),
                  labelText: "Şifre",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.length < 6
                    ? "Şifre en az 6 karakter"
                    : null,
                onSaved: (value) =>
                _sifre = value,
              ),

              const SizedBox(height: 20),

              /// SUBMIT BUTTON
              SocialLoginButton(
                buttonText: buttonText,
                buttonColor:
                Theme.of(context).primaryColor,
                onPressed: () =>
                    _formSubmit(context),
              ),

              const SizedBox(height: 12),

              /// LOGIN / REGISTER SWITCH
              TextButton(
                onPressed: _formDegistir,
                child: Text(linkText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
