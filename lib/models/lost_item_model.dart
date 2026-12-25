import 'package:cloud_firestore/cloud_firestore.dart';

class LostItem {

  final String? id;
  final String title;
  final String description;
  final String? imageUrl;
  final String location;
  final DateTime date;
  final String userId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  

  LostItem({
    this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.location,
    required this.date,
    required this.userId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  
  });

  // Convert LostItem to Firestore Map

  Map<String, dynamic> toLostMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'location': location,
      'lostAt': Timestamp.fromDate(date),
      'userId': userId,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Convert LostItem to FoundItem Firestore Map

  Map<String, dynamic> toFoundMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'location': location,
      'foundAt': Timestamp.fromDate(date),
      'userId': userId,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Convert Firestore Map to LostItem

  factory LostItem.fromLostMap(
      Map<String, dynamic> map, String documentId) {

    return LostItem(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      location: map['location'] ?? '',
      date: (map['lostAt'] as Timestamp).toDate(),
      userId: map['userId'] ?? '',
      status: map['status'] ?? 'Active',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Convert Firestore Map to FoundItem

  factory LostItem.fromFoundMap(
      Map<String, dynamic> map, String documentId) {

    return LostItem(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      location: map['location'] ?? '',
      date: (map['foundAt'] as Timestamp).toDate(),
      userId: map['userId'] ?? '',
      status: map['status'] ?? 'Active',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }
}