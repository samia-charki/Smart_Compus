import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collection = "reports";

  // Ajouter un signalement
  Future<void> sendReport(ReportModel report) async {
    await _firestore.collection(collection).add(report.toMap());
  }

  // Récupérer tous les signalements
  Stream<QuerySnapshot> getReports() {
    return _firestore
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Modifier le statut
  Future<void> updateStatus(String documentId, String status) async {
    await _firestore.collection(collection).doc(documentId).update({
      'status': status,
    });
  }

  // Supprimer un signalement
  Future<void> deleteReport(String documentId) async {
    await _firestore.collection(collection).doc(documentId).delete();
  }
}