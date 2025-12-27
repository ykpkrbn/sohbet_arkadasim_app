import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../pages/chats/chat_page.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// INIT (login sonrası çağır)
  Future<void> init(String uid) async {
    // 🔐 Permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 📌 Token kaydet
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveToken(uid, token);
    }

    // 🔄 Token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _saveToken(uid, newToken);
    });

    // 🔔 APP AÇIKKEN
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('🔔 Foreground: ${message.notification?.title}');
    });

    // 👉 APP ARKA PLANDAYKEN BİLDİRİME TIKLAMA
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNotificationClick(message);
    });

    // 👉 APP KAPALIYKEN BİLDİRİME TIKLAMA
    final initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _handleNotificationClick(initialMessage);
    }
  }

  /// 🔥 Bildirime tıklanınca
  void _handleNotificationClick(RemoteMessage message) {
    final data = message.data;

    if (data['type'] == 'chat') {
      final chatId = data['chatId'];
      final senderId = data['senderId'];

      debugPrint('➡️ Navigating to chat: $chatId');

      // Navigation gecikmeli (çok kritik)
      Future.delayed(const Duration(milliseconds: 300), () {
        Get.to(() => ChatPage(
          chatId: chatId,
          otherUserId: senderId,
        ));
      });
    }
  }

  /// 🔐 Firestore token save
  Future<void> _saveToken(String uid, String token) async {
    await _firestore.collection('users').doc(uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }
}
