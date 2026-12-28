import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String itemId;
  final String itemType;
  final String senderId;
  final String receiverId;
  final String message;
  final String status;
  final Timestamp createdAt;

  ContactModel({
    required this.id,
    required this.itemId,
    required this.itemType,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemType': itemType,
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory ContactModel.fromMap(
      Map<String, dynamic> map, String documentId) {
    return ContactModel(
      id: documentId,
      itemId: map['itemId'] ?? '',
      itemType: map['itemType'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}