import 'package:cloud_firestore/cloud_firestore.dart';

class AppUserModel {
  final String id;
  final String name;
  final String nickname;
  final String email;
  final String password;
  final String? profileImageUrl;
  final DateTime? createdAt;
  final DateTime? lastLogin;
  /// 🔴 CHAT STATUS
  final DateTime? lastSeen;
  final String? provider;

  final bool isDeleted;
  final DateTime? deletedAt;


  AppUserModel({
    required this.id,
    required this.name,
    required this.nickname,
    required this.email,
    required this.password,
    this.profileImageUrl,
    this.createdAt,
    this.lastLogin,
    this.lastSeen,
    this.provider,
    this.isDeleted = false,
    this.deletedAt,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    DateTime? _toDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return AppUserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      nickname: json['nickname'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? 'https://images.pexels.com/photos/771742/pexels-photo-771742.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500',
      createdAt: _toDate(json['createdAt']),
      lastLogin: json['lastLogin'] != null
          ? (json['lastLogin'] as Timestamp).toDate()
          : null,
      lastSeen: _toDate(json['lastSeen']),
      provider: json['provider'] ?? '',
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? (json['deletedAt'] as Timestamp).toDate()
          : null,

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nickname': nickname,
      'email': email,
      'password': password,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'lastLogin': lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
      /// 🔥 CHAT STATUS
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'provider': provider,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt != null
          ? Timestamp.fromDate(deletedAt!)
          : null,

    };
  }
}
