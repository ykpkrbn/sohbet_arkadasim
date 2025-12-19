// Flutter temel UI paketleri
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

// State management
import 'package:provider/provider.dart';

// Platforma göre AlertDialog
import 'package:sohbet_arkadasim/common_widget/platform_duyarli_alert_dialog.dart';

// Ortak widgetlar
import '../../common_widget/social_log_in_button.dart';

// Model & ViewModel
import '../../model/user.dart';
import '../../viewmodel/user_model.dart';

// Hata dönüşümleri
import '../hata_exception.dart';

// Email & Şifre giriş ekranı
import 'email_sifre_giris_ve_kayit.dart';

/// ------------------------------------------------------------
/// SIGN IN PAGE
/// ------------------------------------------------------------
///
/// Bu ekran:
/// - Google ile giriş
/// - Facebook ile giriş
/// - Email & Şifre ile giriş
/// işlemlerini başlatır
///
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  /// Firebase veya platformdan gelen hatayı tutar
  PlatformException? _hata;

  // ----------------------------------------------------------
  // GOOGLE İLE GİRİŞ
  // ----------------------------------------------------------
  Future<void> _googleIleGiris(BuildContext context) async {
    final userModel = context.read<UserModel>();

    try {
      AppUser? user = await userModel.signInWithGoogle();

      if (user != null) {
        debugPrint("Google ile giriş başarılı: ${user.userId}");
      }
    } on PlatformException catch (e) {
      _hata = e;
      _hataGoster();
    }
  }

  // ----------------------------------------------------------
  // FACEBOOK İLE GİRİŞ
  // ----------------------------------------------------------
  Future<void> _facebookIleGiris(BuildContext context) async {
    final userModel = context.read<UserModel>();

    try {
      AppUser? user = await userModel.signInWithFacebook();

      if (user != null) {
        debugPrint("Facebook ile giriş başarılı: ${user.userId}");
      }
    } on PlatformException catch (e) {
      _hata = e;
      _hataGoster();
    }
  }

  // ----------------------------------------------------------
  // EMAIL & ŞİFRE SAYFASINA GEÇİŞ
  // ----------------------------------------------------------
  void _emailVeSifreGiris(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => EmailveSifreLoginPage(),
      ),
    );
  }

  // ----------------------------------------------------------
  // HATA GÖSTERME
  // ----------------------------------------------------------
  ///
  /// SchedulerBinding:
  /// build() bittikten sonra dialog açmamızı sağlar
  ///
  void _hataGoster() {
    if (_hata == null) return;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      PlatformAdaptiveAlertDialog(
        title: "Giriş Hatası",
        content: Hatalar.goster(_hata!.code),
        primaryButtonText: "Tamam",
      ).show(context);
    });
  }

  // ----------------------------------------------------------
  // UI
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {

    /// ViewModel state takibi
    final userModel = context.watch<UserModel>();
    final bool yukleniyorMu = userModel.state == ViewState.busy;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sohbet Arkadaşım"),
        elevation: 0,
      ),
      backgroundColor: Colors.grey.shade200,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            /// Başlık
            const Text(
              "Oturum Aç",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            /// GOOGLE LOGIN
            SocialLoginButton(
              buttonText: "Google ile Giriş Yap",
              buttonColor: Colors.white,
              textColor: Colors.black87,
              buttonIcon: Image.asset(
                "assets/images/google-logo.png",
                height: 24,
              ),
              onPressed: yukleniyorMu
                  ? () {}
                  : () => _googleIleGiris(context),
            ),

            /// FACEBOOK LOGIN
            SocialLoginButton(
              buttonText: "Facebook ile Giriş Yap",
              buttonColor: const Color(0xFF334D92),
              buttonIcon: Image.asset(
                "assets/images/facebook-logo.png",
                height: 24,
              ),
              onPressed: yukleniyorMu
                  ? () {}
                  : () => _facebookIleGiris(context),
            ),

            /// EMAIL & ŞİFRE LOGIN
            SocialLoginButton(
              buttonText: "Email ve Şifre ile Giriş Yap",
              buttonIcon: const Icon(
                Icons.email,
                color: Colors.white,
                size: 28,
              ),
              onPressed: yukleniyorMu
                  ? () {}
                  : () => _emailVeSifreGiris(context),
            ),

            /// Loading göstergesi
            if (yukleniyorMu) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
