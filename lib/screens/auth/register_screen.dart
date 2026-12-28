import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _hidden = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    String message = 'Compte créé avec succès';
    try {
      await AuthService().register(
          _name.text.trim(), _email.text.trim(), _password.text);
    } on FirebaseAuthException catch (e) {
      message = e.code == 'email-already-in-use'
          ? 'Cet email est déjà utilisé'
          : 'Erreur : ${e.code}';
    } catch (e) {
      message = 'Erreur : $e';
    }
    if (!mounted) return;
    if (message == 'Compte créé avec succès') {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _loading = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _style(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(colorSchemeSeed: const Color(0xFF1565C0)),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.school,
                          size: 72, color: Color(0xFF1565C0)),
                      const SizedBox(height: 16),
                      const Text('Créer un compte',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _name,
                        decoration:
                            _style('Nom complet', Icons.person_outline),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Entrez votre nom'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _style('Email', Icons.email_outlined),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Email invalide'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        decoration: _style(
                          'Mot de passe',
                          Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(_hidden
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _hidden = !_hidden),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 6
                            ? '6 caractères minimum'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _loading ? null : _register,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: Text(_loading ? 'Patientez...' : "S'inscrire"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Déjà un compte ? Se connecter'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}