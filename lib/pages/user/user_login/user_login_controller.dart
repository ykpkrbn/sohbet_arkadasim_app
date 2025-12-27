import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sohbet_arkadasim_app/pages/user/user_register/user_register_service.dart';

class UserLoginController extends GetxController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  UserRegisterService _userRegisterService = UserRegisterService();

  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FacebookAuth _facebookAuth = FacebookAuth.instance;

  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = true.obs;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // --------------------------------------------------
  // 🔐 ANONİM GİRİŞ
  // --------------------------------------------------
  Future<bool> signInAnonymouslyWithNickname(String nickname) async {
    nickname = nickname.trim().toLowerCase();

    if (nickname.length < 3 || nickname.length > 15) {
      Get.snackbar('Hata', 'Kullanıcı adı 3-15 karakter olmalı');
      return false;
    }

    if (!GetUtils.isUsername(nickname) ||
        nickname.contains('__') ||
        nickname.startsWith(RegExp(r'[0-9]')) ||
        nickname.endsWith('_')) {
      Get.snackbar('Hata', 'Geçersiz kullanıcı adı');
      return false;
    }

    final available = await _userRegisterService.isNicknameAvailable(nickname);

    if (!available) {
      Get.snackbar('Hata', 'Bu kullanıcı adı daha önce alınmış');
      return false;
    }

    isLoading.value = true;

    try {
      final cred = await auth.signInAnonymously();
      final user = cred.user!;
      final uid = user.uid;
      final fcmToken = await _getFcmToken();

      await firestore.runTransaction((tx) async {
        final nicknameDoc = firestore.collection('usernames').doc(nickname);

        final nickSnap = await tx.get(nicknameDoc);
        if (nickSnap.exists) {
          throw 'nickname-already-exists';
        }

        tx.set(nicknameDoc, {
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        tx.set(firestore.collection('users').doc(uid), {
          'id': uid,
          'nickname': nickname,
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'password': '',
          'profileImageUrl': user.photoURL ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
          'provider': 'anonymous',
          'isAnonymous': true,
          'lastLogin': FieldValue.serverTimestamp(),
          'isOnline': true,
          'isDeleted': false,
          'fcmToken': fcmToken ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      Get.snackbar('Başarılı', 'Anonim giriş yapıldı 👋');
      return true;
    } catch (e) {
      if (e == 'nickname-already-exists') {
        Get.snackbar('Hata', 'Bu kullanıcı adı daha önce alınmış');
      } else {
        Get.snackbar('Hata', 'Anonim giriş başarısız');
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  // 🔐 EMAIL + PASSWORD LOGIN (SAFE)
  // --------------------------------------------------
  Future<void> userLogin() async {
    isLoading.value = true;

    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final uid = cred.user!.uid;

      final fcmToken = await _getFcmToken();

      await firestore.collection('users').doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
        'isOnline': true,
        if (fcmToken != null) 'fcmToken': fcmToken,
      });

      Get.snackbar('Başarılı', 'Giriş yapıldı');
    } catch (e) {
      Get.snackbar('Hata', 'Giriş başarısız');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  // 🔥 GOOGLE LOGIN (SAFE)
  // --------------------------------------------------
  Future<void> signInWithGoogle() async {
    isLoading.value = true;

    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await auth.signInWithCredential(credential);
      final user = cred.user!;
      final userRef = firestore.collection('users').doc(user.uid);

      final snap = await userRef.get();

      final fcmToken = await _getFcmToken();

      // 🆕 İlk kez giriyorsa oluştur
      if (!snap.exists) {
        final nickname = _generateNickname(user);

        await firestore.runTransaction((tx) async {
          tx.set(userRef, {
            'id': user.uid,
            'name': user.displayName ?? '',
            'nickname': nickname,
            'email': user.email ?? '',
            'password': '',
            'provider': 'google',
            'profileImageUrl': user.photoURL ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
            'fcmToken': fcmToken ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'lastLogin': FieldValue.serverTimestamp(),
            'isOnline': true,
            'isDeleted': false,
            'isAnonymous': false,
          });

          tx.set(firestore.collection('usernames').doc(nickname), {
            'uid': user.uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });
      } else {
        // 🔁 Normal login
        await userRef.update({
          'lastLogin': FieldValue.serverTimestamp(),
          'isOnline': true,
          if (fcmToken != null) 'fcmToken': fcmToken,
        });
      }

      Get.snackbar('Başarılı', 'Google ile giriş yapıldı');
    } catch (e) {
      Get.snackbar('Hata', 'Google giriş başarısız');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  // 🔥 FACEBOOK LOGIN (SAFE)
  // --------------------------------------------------
  Future<void> signInWithFacebook() async {
    isLoading.value = true;

    try {
      final result = await _facebookAuth.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) return;

      final credential = FacebookAuthProvider.credential(
        result.accessToken!.tokenString,
      );

      final cred = await auth.signInWithCredential(credential);
      final user = cred.user!;
      final userRef = firestore.collection('users').doc(user.uid);

      final snap = await userRef.get();

      final fcmToken = await _getFcmToken();

      if (!snap.exists) {
        final nickname = _generateNickname(user);

        await firestore.runTransaction((tx) async {
          tx.set(userRef, {
            'id': user.uid,
            'name': user.displayName ?? '',
            'nickname': nickname,
            'email': user.email ?? '',
            'password': '',
            'provider': 'facebook',
            'profileImageUrl': user.photoURL ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
            'fcmToken': fcmToken ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'lastLogin': FieldValue.serverTimestamp(),
            'isOnline': true,
            'isDeleted': false,
            'isAnonymous': false,
          });

          tx.set(firestore.collection('usernames').doc(nickname), {
            'uid': user.uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });
      } else {
        await userRef.update({
          'lastLogin': FieldValue.serverTimestamp(),
          'isOnline': true,
          if (fcmToken != null) 'fcmToken': fcmToken,
        });
      }

      Get.snackbar('Başarılı', 'Facebook ile giriş yapıldı');
    } catch (e) {
      Get.snackbar('Hata', 'Facebook giriş başarısız');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  String _generateNickname(User user) {
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!.replaceAll(' ', '_').toLowerCase();
    }
    if (user.email != null) {
      return user.email!.split('@').first.toLowerCase();
    }
    return user.uid.substring(0, 6);
  }

  // --------------------------------------------------
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// Token
  Future<String?> _getFcmToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
