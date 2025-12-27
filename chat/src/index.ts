import * as admin from "firebase-admin";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

admin.initializeApp();

export const sendMessageNotification = onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const message = snap.data();
    const senderId = message.senderId;
    const text = message.text ?? "";
    const chatId = event.params.chatId;

    const chatSnap = await admin.firestore()
      .doc(`chats/${chatId}`)
      .get();

    if (!chatSnap.exists) return;

    const users = chatSnap.data()?.users as string[];
    const recipientId = users.find((u) => u !== senderId);
    if (!recipientId) return;

    const userSnap = await admin.firestore()
      .doc(`users/${recipientId}`)
      .get();

    const fcmToken = userSnap.data()?.fcmToken;
    if (!fcmToken) return;

    const senderSnap = await admin.firestore()
      .doc(`users/${senderId}`)
      .get();

    const senderName = senderSnap.data()?.name ?? "Yeni mesaj";

    await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: senderName,
        body: text,
      },
      data: {
        type: "chat",
        chatId,
        senderId,
      },
    });
  }
);
