import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authState => _auth.authStateChanges();

  Future<void> register(String fullName, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    final user =
        UserModel(uid: result.user!.uid, fullName: fullName, email: email);
    try {
      await _db.collection('Users').doc(user.uid).set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await result.user!.delete(); // évite un compte sans profil
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() => _auth.signOut();

    Stream<UserModel?> profile() {
        final uid = _auth.currentUser?.uid;
        if (uid == null) return Stream.value(null);
       return _db.collection('Users').doc(uid).snapshots().map((doc) =>
        doc.exists ? UserModel.fromMap(doc.data()!) : null);
  }

  Future<void> updateName(String name) => _db
      .collection('Users')
      .doc(_auth.currentUser!.uid)
      .update({'FullName': name});
}