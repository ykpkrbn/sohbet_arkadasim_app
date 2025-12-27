import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

String formatChatTime(Timestamp? timestamp) {
  if (timestamp == null) return '';

  final DateTime date = timestamp.toDate();
  final Duration diff = DateTime.now().difference(date);

  if (diff.inMinutes < 1) {
    return 'Az önce';
  }
  else if (diff.inMinutes < 60) {
    return '${diff.inMinutes} dk önce';
  }
  else if (diff.inHours < 24) {
    return '${diff.inHours} saat önce';
  }
  else if (diff.inDays < 7) {
    return '${diff.inDays} gün önce';
  }
  else {
    return DateFormat('dd.MM.yyyy').format(date);
  }
}
