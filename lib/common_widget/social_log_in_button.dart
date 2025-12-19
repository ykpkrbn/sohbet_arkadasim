import 'package:flutter/material.dart';

/// SocialLoginButton, Google / Facebook gibi
/// sosyal giriş işlemleri için kullanılan özelleştirilebilir bir butondur.
class SocialLoginButton extends StatelessWidget {

  /// Buton üzerinde gösterilecek yazı
  final String buttonText;

  /// Butonun arka plan rengi
  final Color buttonColor;

  /// Yazının rengi
  final Color textColor;

  /// Butonun köşe yuvarlaklığı
  final double radius;

  /// Butonun yüksekliği
  final double height;

  /// Butonun sol tarafında gösterilecek ikon
  /// (Google, Facebook iconu gibi)
  final Widget? buttonIcon;

  /// Butona tıklandığında çalışacak fonksiyon
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.buttonColor = Colors.purple,
    this.textColor = Colors.white,
    this.radius = 16,
    this.height = 48,
    this.buttonIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      width: double.infinity,
      height: height,

      /// ElevatedButton modern Flutter butonudur
      child: ElevatedButton(
        onPressed: onPressed,

        /// Butonun stil ayarları
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),

        /// İçerik yapısı
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            /// Sol taraf (ikon veya boşluk)
            buttonIcon ?? const SizedBox(width: 24),

            /// Orta kısım (buton yazısı)
            Text(
              buttonText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),

            /// Sağ taraf (ikonun simetri için opacity ile gizlenmiş hali)
            buttonIcon != null
                ? Opacity(opacity: 0, child: buttonIcon)
                : const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }
}
