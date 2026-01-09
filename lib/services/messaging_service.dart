import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';

class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // Get chat ID between two users (consistent ordering)
  String _getChatId(String userId1, String userId2) {
    List<String> ids = [userId1, userId2];
    ids.sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Send message
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String senderName,
    required String message,
    String? appointmentId,
  }) async {
    try {
      final messageId = _uuid.v4();
      final chatId = _getChatId(senderId, receiverId);

      final messageModel = MessageModel(
        id: messageId,
        senderId: senderId,
        receiverId: receiverId,
        senderName: senderName,
        message: message,
        timestamp: DateTime.now(),
        isRead: false,
        appointmentId: appointmentId,
      );

      // Add message to chat subcollection
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(messageModel.toMap());

      // Update chat metadata
      await _firestore.collection('chats').doc(chatId).set({
        'participants': [senderId, receiverId],
        'lastMessage': message,
        'lastMessageTime': Timestamp.fromDate(DateTime.now()),
        'lastMessageSenderId': senderId,
        'lastMessageSenderName': senderName,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  // Get messages stream between two users
  Stream<List<MessageModel>> getMessages({
    required String userId1,
    required String userId2,
  }) {
    final chatId = _getChatId(userId1, userId2);

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList());
  }

  // Get all chats for a user
  Stream<List<Map<String, dynamic>>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'chatId': doc.id,
                  ...doc.data(),
                })
            .toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead({
    required String userId1,
    required String userId2,
    required String currentUserId,
  }) async {
    try {
      final chatId = _getChatId(userId1, userId2);

      // Get all unread messages from the other user
      QuerySnapshot unreadMessages = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('receiverId', isEqualTo: currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      // Batch update
      WriteBatch batch = _firestore.batch();
      for (var doc in unreadMessages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Error marking messages as read: $e');
    }
  }

  // Get unread message count for a user
  Stream<int> getUnreadMessageCount(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      int totalUnread = 0;
      
      for (var chatDoc in snapshot.docs) {
        final chatId = chatDoc.id;
        final unreadSnapshot = await _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .where('receiverId', isEqualTo: userId)
            .where('isRead', isEqualTo: false)
            .get();
        
        totalUnread += unreadSnapshot.docs.length;
      }
      
      return totalUnread;
    });
  }

  // Delete message
  Future<void> deleteMessage({
    required String userId1,
    required String userId2,
    required String messageId,
  }) async {
    try {
      final chatId = _getChatId(userId1, userId2);
      
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      throw Exception('Error deleting message: $e');
    }
  }

  // Get chat metadata
  Future<Map<String, dynamic>?> getChatMetadata({
    required String userId1,
    required String userId2,
  }) async {
    try {
      final chatId = _getChatId(userId1, userId2);
      
      DocumentSnapshot doc = await _firestore
          .collection('chats')
          .doc(chatId)
          .get();

      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching chat metadata: $e');
    }
  }
}
