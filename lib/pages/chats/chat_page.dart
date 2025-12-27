import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'chat_controller.dart';
import 'chat_message_model.dart';

class ChatPage extends StatelessWidget {
  final String chatId;
  final String otherUserId;

  const ChatPage({super.key, required this.chatId, required this.otherUserId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ChatController(chatId: chatId, otherUserId: otherUserId),
    );

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      // ================= APP BAR =================
      appBar: AppBar(
        titleSpacing: 0,
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: controller.otherUserStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.data() == null) {
              return const Text("Sohbet");
            }

            final user = snapshot.data!.data()!;
            final lastSeen = user['lastSeen'] as Timestamp?;

            final isDeleted = user['isDeleted'] == true;

            bool online(Timestamp? t) {
              if (t == null) return false;
              return DateTime.now().difference(t.toDate()).inMinutes < 2;
            }

            return Row(
              children: [
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 18,
                  backgroundImage: isDeleted || user['profileImageUrl'] == ''
                      ? null
                      : NetworkImage(user['profileImageUrl']),
                  child: isDeleted
                      ? const Icon(Icons.person_off)
                      : null,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isDeleted ? "Silinmiş Kullanıcı" : user['name'],
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isDeleted
                          ? "Bu hesap silinmiştir"
                          : online(lastSeen)
                          ? "Online"
                          : "Son görülme: ${_formatLastSeen(lastSeen)}",
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),

      // ================= BODY =================
      body: Column(
        children: [
          /// 💬 MESAJLAR
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: controller.messagesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final msg = ChatMessageModel.fromJson(
                      docs[index].id,
                      docs[index].data(),
                    );

                    final isMe = msg.senderId == controller.currentUid;

                    if (!isMe && msg.readAt == null) {
                      controller.markAsReadOnce(msg);
                    }

                    return _MessageBubble(
                      message: msg,
                      isMe: isMe,
                      onReply: () => controller.setReply(msg),
                    );
                  },
                );
              },
            ),
          ),

          /// 🔁 INPUT ÜSTÜ REPLY PREVIEW
          Obx(() {
            final reply = controller.replyMessage.value;
            if (reply == null) return const SizedBox();

            return Container(
              margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(color: colors.primary, width: 4),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      reply.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: controller.clearReply,
                  ),
                ],
              ),
            );
          }),

          /// ✍️ INPUT
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: theme.cardColor,
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 4),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.messageController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: "Mesaj yaz...",
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primary,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        size: 18,
                        color: Colors.white,
                      ),
                      onPressed: controller.sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatLastSeen(Timestamp? t) {
    if (t == null) return '';
    final d = t.toDate();
    return "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
  }
}

/// ================= MESSAGE BUBBLE =================

class _MessageBubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool isMe;
  final VoidCallback onReply;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Dismissible(
      key: ValueKey(message.id),
      direction: isMe
          ? DismissDirection.endToStart
          : DismissDirection.startToEnd,
      confirmDismiss: (_) async {
        onReply();
        return false;
      },
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            color: isMe ? colors.primary : theme.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              /// 🔁 BALON İÇİ REPLY PREVIEW (BURASI EKSİKTİ 🔥)
              if (message.replyToText != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isMe
                        ? Colors.white.withOpacity(0.15)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border(
                      left: BorderSide(color: colors.primary, width: 3),
                    ),
                  ),
                  child: Text(
                    message.replyToText!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: isMe ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),

              /// 📨 MESAJ
              Text(
                message.text,
                style: textTheme.bodyMedium?.copyWith(
                  color: isMe ? Colors.white : null,
                ),
              ),

              const SizedBox(height: 4),

              /// ⏱️ SAAT + TICK
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _time(message.createdAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: isMe ? Colors.white70 : null,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      message.readAt != null ? Icons.done_all : Icons.done,
                      size: 14,
                      color: message.readAt != null
                          ? colors.secondary
                          : Colors.white70,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _time(Timestamp t) {
    final d = t.toDate();
    return "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
  }
}
