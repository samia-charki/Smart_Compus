import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/lost_item_model.dart';
import 'firebase_service.dart';

class FirestoreService {

  // Ajouter un objet perdu
  Future<void> addLostItem(LostItem item) async {
    await FirebaseService.lostItems.add(item.toMap());
  }

  // Ajouter un objet trouvé
  Future<void> addFoundItem(LostItem item) async {
    await FirebaseService.foundItems.add(item.toMap());
  }

  // Récupérer les objets perdus
  Stream<List<LostItem>> getLostItems() {
    return FirebaseService.lostItems
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LostItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Récupérer les objets trouvés
  Stream<List<LostItem>> getFoundItems() {
    return FirebaseService.foundItems
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LostItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Modifier un objet perdu
  Future<void> updateLostItem(
      String id, Map<String, dynamic> data) async {
    await FirebaseService.lostItems.doc(id).update(data);
  }

  // Modifier un objet trouvé
  Future<void> updateFoundItem(
      String id, Map<String, dynamic> data) async {
    await FirebaseService.foundItems.doc(id).update(data);
  }

  // Supprimer un objet perdu
  Future<void> deleteLostItem(String id) async {
    await FirebaseService.lostItems.doc(id).delete();
  }

  // Supprimer un objet trouvé
  Future<void> deleteFoundItem(String id) async {
    await FirebaseService.foundItems.doc(id).delete();
  }
}