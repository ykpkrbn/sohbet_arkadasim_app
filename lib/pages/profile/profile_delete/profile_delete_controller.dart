import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class ProfileDeleteController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxBool isLoading = false.obs;

  Future<void> deleteProfile() async {
    try {
      isLoading.value = true;

      final user = _auth.currentUser;
      if (user == null) return;

      final uid = user.uid;


      /// 🔥 1. USER'I ANONİM HALE GETİR
      await _firestore.collection('users').doc(uid).update({
        'name': 'Silinmiş Kullanıcı',
        'nickname': 'deleted_user',
        'profileImageUrl': '',
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
      });

      /// 🔥 2. AUTH USER DELETE
      await user.delete();

    } catch (e) {
      Get.snackbar(
        "Hata",
        "Profil silinemedi. Lütfen tekrar giriş yapıp deneyin.",
      );
    } finally {
      isLoading.value = false;
    }
  }
}
