import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType {
  text,
  image,
  system,
}

class ChatMessageModel {
  final String id;
  final String senderId;
  final String text;
  final MessageType type;

  final Timestamp createdAt;
  final Timestamp? readAt;

  // 🔥 REPLY
  final String? replyToMessageId;
  final String? replyToText;
  final String? replyToSenderId;

  final bool deletedForEveryone;
  final List<String> deletedFor;

  final Map<String, List<String>> reactions;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.readAt,
    this.type = MessageType.text,
    this.replyToMessageId,
    this.replyToText,
    this.replyToSenderId,
    this.deletedForEveryone = false,
    this.deletedFor = const [],
    this.reactions = const {},
  });

  factory ChatMessageModel.fromJson(String id, Map<String, dynamic> json) {
    return ChatMessageModel(
      id: id,
      senderId: json['senderId'],
      text: json['text'] ?? '',
      createdAt: json['createdAt'],
      readAt: json['readAt'],
      type: MessageType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => MessageType.text,
      ),
      replyToMessageId: json['replyToMessageId'],
      replyToText: json['replyToText'],
      replyToSenderId: json['replyToSenderId'],
      deletedForEveryone: json['deletedForEveryone'] ?? false,
      deletedFor: List<String>.from(json['deletedFor'] ?? []),
      reactions: Map<String, List<String>>.from(
        (json['reactions'] ?? {}).map(
              (k, v) => MapEntry(k, List<String>.from(v)),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'text': text,
      'createdAt': createdAt,
      'readAt': readAt,
      'type': type.name,
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
      'replyToSenderId': replyToSenderId,
      'deletedForEveryone': deletedForEveryone,
      'deletedFor': deletedFor,
      'reactions': reactions,
    };
  }
}
