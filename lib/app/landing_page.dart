import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/user_model.dart';
import 'home_page.dart';
import 'sign_in/sign_in_page.dart';

/// ------------------------------------------------------------
/// LANDING PAGE
/// ------------------------------------------------------------
///
/// Uygulamanın açılış noktasıdır.
/// Auth durumuna göre:
/// - Kullanıcı yoksa → SignInPage
/// - Kullanıcı varsa → HomePage
/// - İşlem devam ediyorsa → Loading
///
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {

    /// UserModel’i dinliyoruz
    final userModel = context.watch<UserModel>();

    /// --------------------------------------------------------
    /// AUTH DURUMU KONTROLÜ
    /// --------------------------------------------------------
    if (userModel.state == ViewState.busy) {
      /// Firebase'den kullanıcı bilgisi çekiliyor
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    /// --------------------------------------------------------
    /// KULLANICI YOK → SIGN IN
    /// --------------------------------------------------------
    if (userModel.user == null) {
      return const SignInPage();
    }

    /// --------------------------------------------------------
    /// KULLANICI VAR → HOME
    /// --------------------------------------------------------
    return HomePage(user: userModel.user!);
  }
}
