import 'dart:convert';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';

const _navy = Color(0xFF05215A);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _stream = AuthService().profile();
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _filled = false;
  bool _hidden = true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 400, imageQuality: 60);
      if (image == null) return;
      final photo = base64Encode(await image.readAsBytes());
      if (photo.length > 700000) {
        _message('Image trop grande, choisissez-en une autre');
        return;
      }
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .update({'photoUrl': photo});
      _message('Photo enregistrée');
    } catch (e) {
      _message('Erreur : $e');
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final password = _password.text;
    if (name.isEmpty) return _message('Entrez votre nom');
    if (password.isNotEmpty && password.length < 6) {
      return _message('Mot de passe : 6 caractères minimum');
    }
    setState(() => _saving = true);
    try {
      await AuthService().updateName(name);
      if (password.isNotEmpty) {
        await FirebaseAuth.instance.currentUser!.updatePassword(password);
        _password.clear();
      }
      _message('Modifications enregistrées');
    } on FirebaseAuthException catch (e) {
      _message(e.code == 'requires-recent-login'
          ? 'Déconnectez-vous puis reconnectez-vous avant de changer '
              'le mot de passe'
          : 'Erreur : ${e.code}');
    } catch (e) {
      _message('Erreur : $e');
    }
    if (mounted) setState(() => _saving = false);
  }

  void _logout() {
    Navigator.of(context).popUntil((r) => r.isFirst);
    AuthService().logout();
  }

  ImageProvider? _photo(String value) {
    if (value.isEmpty) return null;
    try {
      return MemoryImage(base64Decode(value));
    } catch (_) {
      return null; // ancienne valeur qui n'est pas une image
    }
  }

  Widget _header(UserModel user) {
    final photo = _photo(user.photoUrl);
    return ClipPath(
      clipper: _WaveClipper(),
      child: Container(
        color: const Color.fromARGB(255, 62, 91, 186),
        width: double.infinity,
        padding: const EdgeInsets.only(bottom: 54),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (Navigator.canPop(context))
                      const BackButton(color: Colors.white),
                    const Spacer(),
                    IconButton.filled(
                      tooltip: 'Se déconnecter',
                      onPressed: _logout,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white12,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.logout, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x66A9C4FF), blurRadius: 24),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 52,
                      backgroundColor: const Color(0xFFDDE6FF),
                      backgroundImage: photo,
                      child: photo == null
                          ? const Icon(Icons.school, size: 52, color: _navy)
                          : null,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton(
                      tooltip: 'Changer la photo',
                      onPressed: _pickPhoto,
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF5075EA),
                        side: const BorderSide(color: Colors.white, width: 2),
                      ),
                      icon: const Icon(Icons.photo_camera,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(user.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user.email,
                  style: const TextStyle(color: Color(0xFFD6E2FF))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 12),
          Text(text,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  InputDecoration _input({String? hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xE6FFFFFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _card() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0x33FFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white38),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFDDE6FF),
                    child: Icon(Icons.settings, color: _navy, size: 30),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Modifier vos informations',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text(
                            'Vous pouvez modifier votre nom, mot de passe '
                            'et photo de profil.',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
              _label(Icons.person, 'Nom complet'),
              TextField(
                controller: _name,
                style: const TextStyle(color: _navy),
                decoration: _input(),
              ),
              _label(Icons.lock, 'Nouveau mot de passe'),
              TextField(
                controller: _password,
                obscureText: _hidden,
                style: const TextStyle(color: _navy),
                decoration: _input(
                  hint: 'Entrez votre nouveau mot de passe',
                  suffix: IconButton(
                    icon: Icon(
                        _hidden ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _navy,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.save),
                label: Text(
                    _saving ? 'Patientez...' : 'Enregistrer les modifications',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glow(Alignment position, Color color) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: position,
            radius: 0.8,
            colors: [color, color.withAlpha(0)],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_navy, Color(0xFF2D6FC2), Color(0xFF9AD6EE)],
                ),
              ),
            ),
          ),
          _glow(const Alignment(-1.2, -0.2), const Color(0xCC35D0DD)),
          _glow(const Alignment(1.3, 0.1), const Color(0xCC8B6BE8)),
          _glow(const Alignment(-1.2, 0.6), const Color(0xCC5075EA)),
          //_glow(const Alignment(-1.2, 0.6), const Color(0xCCF0BC6A)),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(Icons.park, size: 60, color: Color(0x66153E75)),
                Icon(Icons.account_balance,
                    size: 150, color: Color(0x66153E75)),
                Icon(Icons.park, size: 80, color: Color(0x66153E75)),
              ],
            ),
          ),
          StreamBuilder<UserModel?>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.white));
              }
              final user = snapshot.data;
              if (user == null) {
                return Center(
                  child: FilledButton(
                    onPressed: _logout,
                    child: const Text('Profil introuvable. Se déconnecter'),
                  ),
                );
              }
              if (!_filled) {
                _name.text = user.fullName;
                _filled = true;
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 140),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [
                        _header(user),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: _card(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..lineTo(0, h - 40)
      ..quadraticBezierTo(w * 0.25, h - 55, w * 0.5, h - 10)
      ..quadraticBezierTo(w * 0.75, h + 8, w, h - 65)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}