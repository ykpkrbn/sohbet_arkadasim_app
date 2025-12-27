import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePasswordController extends GetxController {
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final oldPasswordVisible = false.obs;
  final newPasswordVisible = false.obs;
  final confirmPasswordVisible = false.obs;

  final isLoading = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  void changePassword() async {
    final oldPass = oldPasswordController.text.trim();
    final newPass = newPasswordController.text.trim();
    final confirmPass = confirmPasswordController.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      Get.snackbar("Hata", "Lütfen tüm alanları doldurun");
      return;
    }

    if (newPass != confirmPass) {
      Get.snackbar("Hata", "Yeni şifreler uyuşmuyor");
      return;
    }

    try {
      isLoading.value = true;

      final user = _auth.currentUser!;
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: oldPass);

      // 🔑 Reauthenticate
      await user.reauthenticateWithCredential(cred);

      // 🔑 Update password
      await user.updatePassword(newPass);

      await _firestore.collection('users').doc(user.uid).update({
        'password': newPass,
      });


      Get.snackbar("Başarılı", "Şifre başarıyla değiştirildi");
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    } on FirebaseAuthException catch (e) {
      Get.snackbar("Hata", e.message ?? "Bir hata oluştu");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
