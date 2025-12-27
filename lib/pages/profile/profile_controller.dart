import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../user/user/user_model.dart';
import 'profile_anonim_create/profile_anonim_create_page.dart';

class ProfileController extends GetxController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Kullanıcı verisini live-stream eden Rx
  Rxn<AppUserModel> myUser = Rxn<AppUserModel>();

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    listenUser();
  }

  /// 🔥 Firestore’daki users/{uid} dökümanını anlık dinler
  void listenUser() {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      myUser.value = null;
      return;
    }

    firestore.collection('users').doc(uid).snapshots().listen((doc) {
      if (!doc.exists || doc.data() == null) {
        myUser.value = null;
        return;
      }

      final data = doc.data()!;
      myUser.value = AppUserModel.fromJson(data);
    });
  }

  /// Çıkış
  Future<void> logout() async {
    isLoading.value = true;
    await auth.signOut();
    await _googleSignIn.signOut();
    await FacebookAuth.instance.logOut();
    myUser.value = null;
    isLoading.value = false;
  }

  String formatDate(DateTime? dt) {
    if (dt == null) return 'Bilinmiyor';
    final d = dt.toLocal();
    return "${d.day.toString().padLeft(2, '0')}"
        ".${d.month.toString().padLeft(2, '0')}"
        ".${d.year} "
        "${d.hour.toString().padLeft(2, '0')}:"
        "${d.minute.toString().padLeft(2, '0')}";
  }

  bool get isAnonymous {
    return auth.currentUser?.isAnonymous == true ||
        myUser.value?.provider == 'anonymous';
  }

  void goToLinkAccount() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Hesabını Bağla",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 🔥 SENARYO 1: Email ile bağla
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text("Email ile bağla"),
              onTap: ()  {
                // 👉 Email link page
                Get.to(()=> ProfileAnonimCreatePage());
              },
            ),

            // 🔥 SENARYO 2: Google ile bağla
            ListTile(
              leading: const Icon(FontAwesomeIcons.google),
              title: const Text("Google ile bağla"),
              onTap: () async{
                // 👉 Google link
                await _linkWithGoogle();
              },
            ),

            // 🔥 SENARYO 3: Facebook ile bağla
            ListTile(
              leading: const Icon(FontAwesomeIcons.facebook),
              title: const Text("Facebook ile bağla"),
              onTap: () async {
                // 👉 Facebook link
               await _linkWithFacebook();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _linkWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      final user = auth.currentUser!;
      await user.linkWithCredential(credential);

      await firestore.collection('users').doc(user.uid).update({
        'provider': 'email',
        'email': email,
        'password': password, // ⚠️ istersen hashlersin
      });

      Get.back();
      Get.snackbar('Başarılı', 'Email hesabı bağlandı 🎉');
    } on FirebaseAuthException catch (e) {
      _handleLinkError(e);
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> _linkWithGoogle() async {
    try {
      isLoading.value = true;

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final user = auth.currentUser!;
      await user.linkWithCredential(credential);

      // 🔥 Firestore UPDATE (SADECE GEREKENLER)
      await firestore.collection('users').doc(user.uid).update({
        'provider': 'google',
        'email': user.email ?? googleUser.email,
        'name': user.displayName ?? googleUser.displayName,
        'profileImageUrl': user.photoURL ?? googleUser.photoUrl,
      });

      Get.back(); // bottomSheet kapat
      Get.snackbar('Başarılı', 'Google hesabı bağlandı 🎉');
    } on FirebaseAuthException catch (e) {
      _handleLinkError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _linkWithFacebook() async {
    try {
      isLoading.value = true;

      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) return;

      final credential = FacebookAuthProvider.credential(
        result.accessToken!.tokenString,
      );

      final user = auth.currentUser!;
      await user.linkWithCredential(credential);

      await firestore.collection('users').doc(user.uid).update({
        'provider': 'facebook',
        'email': user.email,
        'name': user.displayName,
        'profileImageUrl': user.photoURL,
      });

      Get.back();
      Get.snackbar('Başarılı', 'Facebook hesabı bağlandı 🎉');
    } on FirebaseAuthException catch (e) {
      _handleLinkError(e);
    } finally {
      isLoading.value = false;
    }
  }


  void _handleLinkError(FirebaseAuthException e) {
    String msg = 'Bir hata oluştu';

    if (e.code == 'credential-already-in-use') {
      msg = 'Bu hesap başka bir kullanıcıya bağlı';
    } else if (e.code == 'email-already-in-use') {
      msg = 'Bu email zaten kullanılıyor';
    } else if (e.code == 'provider-already-linked') {
      msg = 'Bu sağlayıcı zaten bağlı';
    }

    Get.snackbar('Hata', msg);
  }


}
