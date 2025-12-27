import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../user/user/user_model.dart';

class ProfileEditController extends GetxController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Text Controllers
  late TextEditingController nameController;
  late TextEditingController userNameController;


  /// UI State
  RxBool isLoading = false.obs;

  /// Current User
  final AppUserModel user;

  ProfileEditController({required this.user}) {
    nameController = TextEditingController(text: user.name ?? '');
    userNameController = TextEditingController(text: user.nickname ?? '');

  }

  @override
  void onClose() {
    userNameController.dispose();
    nameController.dispose();
    super.onClose();
  }

  /// --------------------------------------------------
  /// SAVE
  /// --------------------------------------------------
  Future<void> saveProfile() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) return;

    final newName = nameController.text.trim();
    final newNickname  = userNameController.text.trim();

    /// -----------------------------
    /// VALIDATION
    /// -----------------------------

    if (newName.isEmpty) {
      Get.snackbar("Hata", "Adı soyadı boş olamaz");
      return;
    }

    if (newNickname.isEmpty) {
      Get.snackbar("Hata", "Kullanıcı adı boş olamaz");
      return;
    }

    if (newName.length < 2 || newName.length > 30) {
      Get.snackbar("Hata", "İsim 2-30 karakter arası olmalıdır");
      return;
    }

    if (newNickname.length < 3 || newNickname.length > 15) {
      Get.snackbar("Hata", "Kullanıcı adı 3-15 karakter arası olmalıdır");
      return;
    }

    if (!GetUtils.isUsername(newNickname)) {
      Get.snackbar("Hata", "Geçersiz kullanıcı adı formatı");
      return;
    }

    if (newNickname.contains(' ') ||
        newNickname.startsWith(RegExp(r'[0-9]')) ||
        newNickname.endsWith('_') ||
        newNickname.contains('__')) {
      Get.snackbar("Hata", "Geçersiz kullanıcı adı");
      return;
    }

    if (newName.contains(RegExp(r'[0-9]'))) {
      Get.snackbar("Hata", "İsim rakam içeremez");
      return;
    }

    isLoading.value = true;

    try {
      final userRef = firestore.collection('users').doc(uid);
      final usernamesRef = firestore.collection('usernames');

      await firestore.runTransaction((transaction) async {
        /// -----------------------------
        /// NAME UPDATE
        /// -----------------------------
        if (newName != user.name) {
          transaction.update(userRef, {'name': newName});
        }

        /// -----------------------------
        /// NICKNAME UPDATE
        /// -----------------------------
        if (newNickname != user.nickname) {
          final newNickRef = usernamesRef.doc(newNickname);
          final oldNickRef = usernamesRef.doc(user.nickname);

          final newNickSnap = await transaction.get(newNickRef);

          if (newNickSnap.exists) {
            throw Exception('nickname-already-exists');
          }

          /// Yeni nickname rezerve et
          transaction.set(newNickRef, {
            'uid': uid,
            'updatedAt': FieldValue.serverTimestamp(),
          });

          /// Eski nickname sil
          transaction.delete(oldNickRef);

          /// User doc güncelle
          transaction.update(userRef, {
            'nickname': newNickname,
          });
        }
      });

      Get.back();
      Get.snackbar("Başarılı", "Profil güncellendi");
    } catch (e) {
      Get.snackbar("Hata", e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
