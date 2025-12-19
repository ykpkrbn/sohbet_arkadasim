import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import 'app/sohbet_page.dart';
import 'model/user.dart';
import 'viewmodel/chat_view_model.dart';
import 'viewmodel/user_model.dart';

/// Local notification instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

/// 🔥 BACKGROUND mesaj handler
/// ⚠️ TOP-LEVEL olmak zorunda
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.data.isNotEmpty) {
    NotificationHandler.showNotification(message);
  }
}

/// ================================
/// NOTIFICATION HANDLER (SINGLETON)
/// ================================
class NotificationHandler {
  NotificationHandler._internal();
  static final NotificationHandler _instance =
  NotificationHandler._internal();
  factory NotificationHandler() => _instance;

  late BuildContext _context;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// ================================
  /// INITIALIZE
  /// ================================
  Future<void> initialize(BuildContext context) async {
    _context = context;

    /// 🔔 Permission (iOS & Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    /// 🔔 Local notification init
    const androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosInit = DarwinInitializationSettings();

    const initSettings =
    InitializationSettings(android: androidInit, iOS: iosInit);

    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationClick,
    );

    /// 🔥 TOKEN
    _saveToken();

    _fcm.onTokenRefresh.listen((token) {
      _saveToken(token: token);
    });

    /// 🔥 FOREGROUND
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showNotification(message);
    });

    /// 🔥 BACKGROUND
    FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler);

    /// 🔥 TERMINATED / BACKGROUND TAP
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpen);
  }





  /// ================================
  /// TOKEN SAVE
  /// ================================
  Future<void> _saveToken({String? token}) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final fcmToken = token ?? await _fcm.getToken();
      if (fcmToken == null) return;

      await FirebaseFirestore.instance
          .collection("tokens")
          .doc(user.uid)
          .set({
        "token": fcmToken,
        "updatedAt": FieldValue.serverTimestamp(),
        "platform": Theme.of(_context).platform.name,
      });

      debugPrint("✅ FCM token kaydedildi");
    } catch (e) {
      debugPrint("🔥 FCM token kaydedilemedi: $e");
    }
  }

  Future<void> initializeWithUser() async {
    await _saveToken();
  }


  /// ================================
  /// SHOW LOCAL NOTIFICATION
  /// ================================
  static Future<void> showNotification(RemoteMessage message) async {
    final data = message.data;

    final androidDetails = AndroidNotificationDetails(
      'chat_channel',
      'Chat Messages',
      channelDescription: 'Yeni mesaj bildirimleri',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    final notificationDetails =
    NotificationDetails(android: androidDetails, iOS: iosDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      data['title'],
      data['message'],
      notificationDetails,
      payload: jsonEncode(data),
    );
  }

  /// ================================
  /// NOTIFICATION CLICK
  /// ================================
  void _onNotificationClick(NotificationResponse response) {
    if (response.payload == null) return;

    final data = jsonDecode(response.payload!);
    _navigateToChat(data);
  }

  void _handleMessageOpen(RemoteMessage message) {
    _navigateToChat(message.data);
  }

  /// ================================
  /// NAVIGATION
  /// ================================
  void _navigateToChat(Map<String, dynamic> data) {
    final userModel = Provider.of<UserModel>(_context, listen: false);

    Navigator.of(_context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ChatViewModel(
            currentUser: userModel.user!,
            sohbetEdilenUser: AppUser.onlyIdAndPhoto(
              userId: data['gonderenUserID'],
              profilURL: data['profilURL'],
            ),
          ),
          child: SohbetPage(),
        ),
      ),
    );
  }
}
