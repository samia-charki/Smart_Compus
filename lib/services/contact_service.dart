import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact_model.dart';

class ContactService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collection = "contactrequests";

  // Ajouter une demande de contact
  Future<void> sendContactRequest(ContactModel contact) async {
    await _firestore.collection(collection).add(contact.toMap());
  }

  // Récupérer les demandes envoyées
  Stream<QuerySnapshot> getSentRequests(String senderId) {
    return _firestore
        .collection(collection)
        .where('senderId', isEqualTo: senderId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Récupérer les demandes reçues
  Stream<QuerySnapshot> getReceivedRequests(String receiverId) {
    return _firestore
        .collection(collection)
        .where('receiverId', isEqualTo: receiverId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Modifier le statut
  Future<void> updateStatus(String documentId, String status) async {
    await _firestore.collection(collection).doc(documentId).update({
      'status': status,
    });
  }

  // Supprimer une demande
  Future<void> deleteRequest(String documentId) async {
    await _firestore.collection(collection).doc(documentId).delete();
  }
}