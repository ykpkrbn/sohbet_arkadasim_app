import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/bottom_nav_bar/bottom_nav_controller.dart';
import '../../utils/time/time_utils.dart';
import '../chats/chat_page.dart';
import 'home_controller.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/bottom_nav_bar/bottom_nav_controller.dart';
import '../../utils/time/time_utils.dart';
import '../chats/chat_page.dart';
import 'home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    final bottomNavCtrl = Get.find<BottomNavController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Sohbetler")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: controller.chatListStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return _EmptyChatView(
              onStartChat: () => bottomNavCtrl.changeIndex(1),
            );
          }

          final chats = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: chats.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final chat = chats[index].data();
              final users = List<String>.from(chat['users']);

              final otherUserId =
              users.firstWhere((id) => id != controller.currentUid);

              return _ChatTile(
                chatId: chats[index].id,
                otherUserId: otherUserId,
                lastMessage: chat['lastMessage'] ?? '',
                time: chat['lastMessageAt'],
              );
            },
          );
        },
      ),
    );
  }
}


class _ChatTile extends StatelessWidget {
  final String chatId;
  final String otherUserId;
  final String lastMessage;
  final Timestamp? time;

  const _ChatTile({
    required this.chatId,
    required this.otherUserId,
    required this.lastMessage,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(otherUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final user = snapshot.data!.data()!;
        final name = user['name'] ?? '';
        final image = user['profileImageUrl'] ?? '';

        return ListTile(
          onTap: () {
            Get.to(() => ChatPage(
              chatId: chatId,
              otherUserId: otherUserId,
            ));
          },
          leading: CircleAvatar(
            backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
            child: image.isEmpty ? const Icon(Icons.person) : null,
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            formatChatTime(time),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
    );
  }
}


class _EmptyChatView extends StatelessWidget {
  final VoidCallback onStartChat;

  const _EmptyChatView({required this.onStartChat});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 72,
              color: Theme.of(context).primaryColor.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            const Text(
              "Henüz sohbetin yok",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              "Yeni insanlarla sohbet etmeye başla",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onStartChat,
              icon: const Icon(Icons.search),
              label: const Text("Sohbet etmeye başla"),
            ),
          ],
        ),
      ),
    );
  }
}


