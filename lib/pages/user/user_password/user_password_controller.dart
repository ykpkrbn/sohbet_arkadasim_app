import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserPasswordController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController emailController = TextEditingController();
  final RxBool isLoading = false.obs;

  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Hata', 'Geçerli bir email gir');
      return;
    }

    isLoading.value = true;

    try {
      // 🔥 Firestore’dan kullanıcıyı bul
      final query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        Get.snackbar('Hata', 'Bu email ile kayıtlı kullanıcı yok');
        return;
      }

      final data = query.docs.first.data();
      final provider = data['provider'];


      if (provider != 'email') {
        Get.snackbar(
          'Uyarı',
          'Bu hesap Google veya Facebook ile oluşturulmuş.\n'
              'Şifre sıfırlama yapılamaz.',
        );
        return;
      }

      // ✅ Email + Password
      await _auth.sendPasswordResetEmail(email: email);

      Get.snackbar(
        'Başarılı',
        'Şifre sıfırlama maili gönderildi 📩',
      );

      // 👇 snackbar görünsün diye bekle
      await Future.delayed(const Duration(seconds: 2));
      emailController.clear();
      Get.back();
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Hata', e.message ?? 'Bir hata oluştu');
    } catch (e) {
      Get.snackbar('Hata', 'Beklenmeyen bir hata oluştu');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
