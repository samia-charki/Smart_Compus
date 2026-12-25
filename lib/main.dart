import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'screens/home_screen.dart';

import 'screens/auth/auth_gate.dart';


void main() async {
WidgetsFlutterBinding.ensureInitialized();

await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);

runApp(const MyApp());

     runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF1565C0)),
    home: const AuthGate(),
  )); 

}

class MyApp extends StatelessWidget {
const MyApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'Smart Campus',
theme: ThemeData(
primaryColor: const Color(0xFF182848),
colorScheme: ColorScheme.fromSeed(
seedColor: const Color(0xFF182848),
),
useMaterial3: true,
),
home: const HomeScreen(),
);
}
}