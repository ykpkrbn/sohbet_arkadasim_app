import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:sohbet_arkadasim_app/pages/user/user/user_model.dart';
import '../../pages/user/user_login/user_login_page.dart';
import '../bottom_nav_bar/bottom_nav_root.dart';
import '../notification/notification_service.dart';

class AuthController extends GetxController with WidgetsBindingObserver {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FacebookAuth _facebookAuth = FacebookAuth.instance;
  final NotificationService _notificationService = NotificationService();

  Rx<AppUserModel?> currentUser = Rx<AppUserModel?>(null);
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();

    _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        currentUser.value = null;
        isLoading.value = false;
        Get.offAll(() => UserLoginPage());
        return;
      }

      final userRef = _firestore.collection('users').doc(firebaseUser.uid);
      final doc = await userRef.get();
      if (doc.exists) {
        currentUser.value = AppUserModel.fromJson(doc.data()!);
      }

      await _notificationService.init(firebaseUser.uid);

      isLoading.value = false;
      Get.offAll(() => BottomNavRoot());
    });
  }


  Future<void> userLogOut() async {

    await _auth.signOut();
    await _googleSignIn.signOut();
    await _facebookAuth.logOut();

    currentUser.value = null;
    isLoading.value = false;

    Get.offAll(() => UserLoginPage());
  }

}
