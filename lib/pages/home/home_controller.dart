import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String get currentUid => auth.currentUser!.uid;

  /// 🔥 GİRİŞ YAPAN KULLANICININ TÜM SOHBETLERİ
  Stream<QuerySnapshot<Map<String, dynamic>>> chatListStream() {
    return firestore
        .collection('chats')
        .where('users', arrayContains: currentUid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots();
  }

  void markMessagesAsRead(List<QueryDocumentSnapshot> messages) {
    for (var doc in messages) {
      final data = doc.data() as Map<String, dynamic>;

      if (data['senderId'] != currentUid && data['readAt'] == null) {
        doc.reference.update({
          'readAt': FieldValue.serverTimestamp(),
        });
      }
    }
  }
}
