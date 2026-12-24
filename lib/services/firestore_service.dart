import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/lost_item_model.dart';
import 'firebase_service.dart';

class FirestoreService {

  // Instance
  final FirebaseFirestore db = FirebaseService.db;

  // =================================
  // 1. LOST ITEMS
  // =================================

  // Add Lost Item
  Future<String> addLostItem(LostItem item) async {

    DocumentReference doc =
        await FirebaseService.lostItems.add(item.toLostMap());

    return doc.id;
  }

  // Get Lost Items
  Stream<List<LostItem>> getLostItems() {

    return FirebaseService.lostItems
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return LostItem.fromLostMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );

      }).toList();

    });
  }

  // Update Lost Item
  Future<void> updateLostItem(
      String id, Map<String, dynamic> data) async {

    data['updatedAt'] = Timestamp.now();

    await FirebaseService.lostItems.doc(id).update(data);
  }

  // Delete Lost Item
  Future<void> deleteLostItem(String id) async {

    await FirebaseService.lostItems.doc(id).delete();
  }


  // =================================
  // 2. FOUND ITEMS
  // =================================

  // Add Found Item
  Future<String> addFoundItem(LostItem item) async {

    DocumentReference doc =
        await FirebaseService.foundItems.add(item.toFoundMap());

    return doc.id;
  }

  // Get Found Items
  Stream<List<LostItem>> getFoundItems() {

    return FirebaseService.foundItems
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        return LostItem.fromFoundMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );

      }).toList();

    });
  }

  // Update Found Item
  Future<void> updateFoundItem(
      String id, Map<String, dynamic> data) async {

    data['updatedAt'] = Timestamp.now();

    await FirebaseService.foundItems.doc(id).update(data);
  }

  // Delete Found Item
  Future<void> deleteFoundItem(String id) async {

    await FirebaseService.foundItems.doc(id).delete();
  }

}