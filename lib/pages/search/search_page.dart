import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../chats/chat_controller.dart';
import '../chats/chat_page.dart';
import 'search_controller.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MySearchController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kullanıcılar"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: controller.usersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Henüz kullanıcı yok"),
            );
          }

          /// 🔥 KENDİMİZİ FİLTRELİYORUZ
          final users = snapshot.data!.docs
              .where((doc) => doc.data()['id'] != controller.currentUid)
              .toList();

          if (users.isEmpty) {
            return const Center(child: Text("Başka kullanıcı yok"));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final user = users[index].data();

              return _UserCard(
                currentUid: controller.currentUid, // 🔥 BURASI KRİTİK
                userId: user['id'],
                name: user['name'] ?? '',
                nickname: user['nickname'] ?? '',
                imageUrl: user['profileImageUrl'] ?? '',
              );
            },
          );
        },
      ),
    );
  }
}


class _UserCard extends StatelessWidget {
  final String currentUid; // 🔥 EKLENDİ
  final String userId;
  final String name;
  final String nickname;
  final String imageUrl;

  const _UserCard({
    required this.currentUid,
    required this.userId,
    required this.name,
    required this.nickname,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        final chatId = ChatController.generateChatId(
          currentUid,
          userId,
        );

        Get.to(() => ChatPage(
          chatId: chatId,
          otherUserId: userId,
        ));
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage:
              imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: imageUrl.isEmpty
                  ? const Icon(Icons.person, size: 30)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "@$nickname",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chat_bubble_outline,
              color: Theme.of(context).primaryColor,
            )
          ],
        ),
      ),
    );
  }
}
