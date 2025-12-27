import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'chat_message_model.dart';

class ChatController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  final String chatId;
  final String otherUserId;

  final RxBool otherUserDeleted = false.obs;


  ChatController({
    required this.chatId,
    required this.otherUserId,
  });

  final TextEditingController messageController = TextEditingController();
  final Rxn<ChatMessageModel> replyMessage = Rxn<ChatMessageModel>();

  final Set<String> _readMessagesCache = {}; // 🔥 READ CACHE

  String get currentUid => auth.currentUser!.uid;

  // =========================================================
  // 🔑 CHAT ID GENERATOR (STATİK)
  // =========================================================
  static String generateChatId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  // ================= USER =================

  Stream<DocumentSnapshot<Map<String, dynamic>>> otherUserStream() {
    return firestore.collection('users').doc(otherUserId).snapshots();
  }

  // =========================================================
  // 🔥 CHAT YOKSA OLUŞTUR (İLK MESAJDA)
  // =========================================================
  Future<DocumentReference<Map<String, dynamic>>> _ensureChatExists() async {
    final chatRef = firestore.collection('chats').doc(chatId);
    final snap = await chatRef.get();

    if (!snap.exists) {
      await chatRef.set({
        'users': [currentUid, otherUserId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageType': 'text',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': null,
      });
    }

    return chatRef;
  }

  // ================= MESSAGES =================

  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream() {
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ================= SEND =================

  Future<void> sendMessage() async {

    if (otherUserDeleted.value) return; // 🔒 cache guard

    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final reply = replyMessage.value;

    /// 🔥 CHAT VAR MI? YOKSA OLUŞTUR
    final chatRef = await _ensureChatExists();
    final msgRef = chatRef.collection('messages').doc();

    final message = ChatMessageModel(
      id: msgRef.id,
      senderId: currentUid,
      text: text,
      createdAt: Timestamp.now(),
      readAt: null,
      replyToMessageId: reply?.id,
      replyToText: reply?.text,
      replyToSenderId: reply?.senderId,
    );

    messageController.clear();
    replyMessage.value = null;

    await firestore.runTransaction((tx) async {
      tx.set(msgRef, message.toJson());
      tx.update(chatRef, {
        'lastMessage': text,
        'lastMessageType': 'text',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': currentUid,
      });
    });
  }

  // ================= READ =================

  Future<void> markAsReadOnce(ChatMessageModel msg) async {
    if (msg.senderId == currentUid) return;
    if (msg.readAt != null) return;
    if (_readMessagesCache.contains(msg.id)) return;

    _readMessagesCache.add(msg.id);

    await firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(msg.id)
        .update({
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= REPLY =================

  void setReply(ChatMessageModel msg) {
    replyMessage.value = msg;
  }

  void clearReply() {
    replyMessage.value = null;
  }


  Future<void> _loadChatMeta() async {
    final doc = await firestore.collection('chats').doc(chatId).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    final map = data['participantDeleted'] as Map<String, dynamic>?;

    if (map == null) return;

    otherUserDeleted.value = map[otherUserId] == true;
  }


  @override
  void onClose() {
    messageController.dispose();
    _loadChatMeta();
    super.onClose();
  }
}
