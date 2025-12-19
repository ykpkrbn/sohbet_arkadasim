import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'platform_duyarli_widget.dart';

/// PlatformAdaptiveAlertDialog
/// iOS ve Android platformlarına özel alert dialog gösterimi sağlar.
class PlatformAdaptiveAlertDialog extends PlatformDuyarliWidget {

  /// Dialog başlığı
  final String title;

  /// Dialog içeriği
  final String content;

  /// Ana aksiyon butonu yazısı (OK / Evet vb.)
  final String primaryButtonText;

  /// İptal butonu yazısı (opsiyonel)
  final String? cancelButtonText;

  const PlatformAdaptiveAlertDialog({super.key,
    required this.title,
    required this.content,
    required this.primaryButtonText,
    this.cancelButtonText,
  });

  /// Dialogu ekranda gösterir
  /// true  -> ana butona basıldı
  /// false -> iptal butonuna basıldı
  Future<bool> show(BuildContext context) async {
    final result = Platform.isIOS
        ? await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => this,
    )
        : await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => this,
    );

    /// null dönme ihtimaline karşı default false
    return result ?? false;
  }

  /// Android için Material AlertDialog
  @override
  Widget buildAndroidWidget(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: _buildDialogActions(context, isIOS: false),
    );
  }

  /// iOS için CupertinoAlertDialog
  @override
  Widget buildIOSWidget(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(title),
      content: Text(content),
      actions: _buildDialogActions(context, isIOS: true),
    );
  }

  /// Dialog butonlarını platforma göre üretir
  List<Widget> _buildDialogActions(
      BuildContext context, {
        required bool isIOS,
      }) {
    final List<Widget> actions = [];

    /// İptal butonu varsa eklenir
    if (cancelButtonText != null) {
      actions.add(
        isIOS
            ? CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelButtonText!),
        )
            : TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelButtonText!),
        ),
      );
    }

    /// Ana aksiyon butonu
    actions.add(
      isIOS
          ? CupertinoDialogAction(
        isDefaultAction: true,
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(primaryButtonText),
      )
          : TextButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(primaryButtonText),
      ),
    );

    return actions;
  }
}
