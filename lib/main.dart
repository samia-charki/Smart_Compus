import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

     runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF1565C0)),
    home: const AuthGate(),
  )); 
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> testFirestore() async {
    await FirebaseFirestore.instance
        .collection('Users')
        .doc('test_connection')
        .set({
      'name': 'Test User',
      'email': 'test@gmail.com',
      'rôle': 'student',
      'createdAt': FieldValue.serverTimestamp(),
      'uid': 'k231',
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Smart Campus')),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              try {
                await testFirestore();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Firestore Connected Successfully!'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Test Firestore'),
          ),
        ),
      ),
    );
  }
}