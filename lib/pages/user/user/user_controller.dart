
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/pages/user/user/user_model.dart';

class UserController extends GetxController{

  final FirebaseAuth auth = FirebaseAuth.instance;

  /// Aktif kullanıcı (global)
  Rx<AppUserModel?> currentUser = Rx<AppUserModel?>(null);

}