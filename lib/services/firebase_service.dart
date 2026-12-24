import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {

  static final FirebaseFirestore db =
      FirebaseFirestore.instance;

  // Users
  static CollectionReference users =
      db.collection('Users');

  // LostItems
  static CollectionReference lostItems =
      db.collection('LostItems');

  // FoundItems
  static CollectionReference foundItems =
      db.collection('FoundItems');

  // ContactRequests
  static CollectionReference contactRequests =
      db.collection('ContactRequests');

  // Reports
  static CollectionReference reports =
      db.collection('Reports');

}