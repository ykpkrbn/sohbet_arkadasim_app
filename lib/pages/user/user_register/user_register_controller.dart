import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/pages/user/user_register/user_register_service.dart';

class UserRegisterController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final UserRegisterService _userService = UserRegisterService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController nicknameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController password2Controller = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isPassword2Hidden = true.obs;

  // --------------------------------------------------
  // 🔥 DEFAULT USER SCHEMA (SADECE CREATE)
  // --------------------------------------------------
  Map<String, dynamic> defaultUserSchema({
    required String uid,
  }) {
    return {
      'id': uid,
      'name': '',
      'nickname': '',
      'email': '',
      'password': '',
      'provider': 'email',
      'profileImageUrl':
      'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg',
      'fcmToken': '',
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': null,
      'lastSeen': null,
      'isOnline': false,
      'isDeleted': false,
      'deletedAt': null,
    };
  }

  // --------------------------------------------------
  // 🔐 REGISTER
  // --------------------------------------------------
  Future<void> userRegister() async {
    final name = nameController.text.trim().capitalizeFirst ?? '';
    final nickname = nicknameController.text.trim().toLowerCase();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();
    final password2 = password2Controller.text.trim();

    // ---------------- VALIDATION ----------------
    if (name.isEmpty ||
        nickname.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        password2.isEmpty) {
      _error('Lütfen tüm alanları doldurun');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      _error('Geçersiz email formatı');
      return;
    }

    if (password != password2) {
      _error('Şifreler eşleşmiyor');
      return;
    }

    if (password.length < 6 || password.length > 20) {
      _error('Şifre 6-20 karakter olmalıdır');
      return;
    }

    isLoading.value = true;

    try {
      // --------------------------------------------------
      // 🔔 FCM TOKEN (REGISTER'DA 1 KERE)
      // --------------------------------------------------
      final fcmToken = await _messaging.getToken() ?? '';

      // --------------------------------------------------
      // 🔍 NICKNAME CHECK
      // --------------------------------------------------
      final available = await _userService.isNicknameAvailable(nickname);
      if (!available) {
        _error('Bu kullanıcı adı alınmış');
        return;
      }

      // --------------------------------------------------
      // 🔐 AUTH CREATE
      // --------------------------------------------------
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user!;
      await user.updateDisplayName(name);
      final uid = user.uid;

      // --------------------------------------------------
      // 🔥 ATOMIC FIRESTORE CREATE
      // --------------------------------------------------
      await _firestore.runTransaction((tx) async {
        final userDoc = _firestore.collection('users').doc(uid);
        final nicknameDoc =
        _firestore.collection('usernames').doc(nickname);

        final nickSnap = await tx.get(nicknameDoc);
        if (nickSnap.exists) {
          throw Exception('nickname-already-exists');
        }

        tx.set(nicknameDoc, {
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        tx.set(
          userDoc,
          {
            ...defaultUserSchema(uid: uid),
            'name': name,
            'nickname': nickname,
            'email': email,
            'password': password, // sadece email login için
            'provider': 'email',
            'fcmToken': fcmToken, // 🔥 BURASI
            'lastLogin': FieldValue.serverTimestamp(),
            'isOnline': true,
          },
        );
      });

      Get.snackbar('Başarılı', 'Kayıt oluşturuldu 🎉');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _error('Bu email zaten kullanılıyor');
      } else if (e.code == 'weak-password') {
        _error('Şifre çok zayıf');
      } else {
        _error('Bir hata oluştu');
      }
    } catch (e) {
      if (e.toString().contains('nickname-already-exists')) {
        _error('Bu kullanıcı adı alınmış');
      } else {
        _error('Beklenmeyen bir hata oluştu');
      }
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  void _error(String msg) {
    Get.snackbar('Hata', msg, snackPosition: SnackPosition.BOTTOM);
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void togglePassword2Visibility() {
    isPassword2Hidden.value = !isPassword2Hidden.value;
  }

  @override
  void dispose() {
    nameController.dispose();
    nicknameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    password2Controller.dispose();
    super.dispose();
  }
}
