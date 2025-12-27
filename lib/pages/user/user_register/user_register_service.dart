import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sohbet_arkadasim_app/pages/user/user/user_model.dart';

class UserRegisterService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String usersCollection = 'users';
  final String usernamesCollection = 'usernames';

  // Basit kontrol (isteğe bağlı)
  Future<bool> isNicknameAvailable(String nickname) async {
    final q = await _firestore
        .collection(usernamesCollection)
        .doc(nickname.toLowerCase())
        .get();
    return !q.exists;
  }

  // Atomik olarak nickname rezervasyonu ve kullanıcı dokümanı oluşturma
  Future<void> createUserDocumentWithNicknameReservation({
    required String uid,
    required String name,
    required String nickname,
    required String email,
    required String password,
    String? profileImageUrl,
  }) async {
    final usernameDocRef =
    _firestore.collection(usernamesCollection).doc(nickname.toLowerCase());
    final userDocRef = _firestore.collection(usersCollection).doc(uid);

    await _firestore.runTransaction((transaction) async {
      final usernameSnap = await transaction.get(usernameDocRef);
      if (usernameSnap.exists) {
        throw Exception('nickname-already-exists');
      }

      transaction.set(usernameDocRef, {
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.set(userDocRef, {
        'id': uid,
        'name': name,
        'nickname': nickname,
        'email': email,
        'password': password,
        'provider': 'email',
        'profileImageUrl': profileImageUrl ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
      });
    });
  }

  // 🔹 Yeni fonksiyon: uid ile kullanıcı çek
  Future<AppUserModel?> getUserByUid(String uid) async {
    final doc = await _firestore.collection(usersCollection).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return AppUserModel.fromJson(doc.data()!);
    }
    return null;
  }

}