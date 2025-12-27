import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileAnonimCreateController extends GetxController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordAgainController = TextEditingController();

  RxBool isLoading = false.obs;
  RxBool obscure = true.obs;

  /// 🔗 ANONİM → EMAIL BAĞLAMA
  Future<void> linkAnonymousWithEmail() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final passwordAgain = passwordAgainController.text.trim();

    if (email.isEmpty || password.isEmpty || passwordAgain.isEmpty) {
      Get.snackbar('Hata', 'Tüm alanları doldur');
      return;
    }

    if (password.length < 6) {
      Get.snackbar('Hata', 'Şifre en az 6 karakter olmalı');
      return;
    }

    if (password != passwordAgain) {
      Get.snackbar('Hata', 'Şifreler uyuşmuyor');
      return;
    }

    try {
      isLoading.value = true;

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      final user = auth.currentUser!;
      await user.linkWithCredential(credential);

      /// 🔥 Firestore güncelle
      await firestore.collection('users').doc(user.uid).update({
        'provider': 'email',
        'email': email,
        'name': user.displayName ?? '',
        'profileImageUrl': user.photoURL ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
        'password': password, // ⚠️ İstersen hash atarız
        'isAnonymous': false,
        'lastLogin': FieldValue.serverTimestamp(),
        'isOnline': true,
        'isDeleted': false,
      });

      Get.back(); // page
      Get.back(); // bottomSheet
      Get.snackbar('Başarılı', 'Hesabın email ile bağlandı 🎉');
    } on FirebaseAuthException catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  void _handleError(FirebaseAuthException e) {
    String msg = 'Bir hata oluştu';

    switch (e.code) {
      case 'email-already-in-use':
        msg = 'Bu email zaten kullanılıyor';
        break;
      case 'invalid-email':
        msg = 'Geçersiz email';
        break;
      case 'weak-password':
        msg = 'Şifre çok zayıf';
        break;
      case 'credential-already-in-use':
        msg = 'Bu email başka hesaba bağlı';
        break;
    }

    Get.snackbar('Hata', msg);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    passwordAgainController.dispose();
    super.onClose();
  }
}
