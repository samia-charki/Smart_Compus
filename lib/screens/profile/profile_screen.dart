import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _indigo = Color.fromARGB(255, 27, 70, 120);
  static const _violet = Color.fromARGB(255, 34, 65, 131);

  Future<void> _editName(BuildContext context, String current) async {
    var value = current;
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 0, 24, MediaQuery.of(sheet).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Modifier le nom',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: current,
              onChanged: (v) => value = v,
              decoration: InputDecoration(
                labelText: 'Nom complet',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 14, 106, 146),
                  minimumSize: const Size.fromHeight(50)),
              onPressed: () => Navigator.pop(sheet, value.trim()),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      await AuthService().updateName(name);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  Widget _tile(IconData icon, String title, String subtitle, Color color,
      {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: Colors.white),
          ),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, UserModel user) {
    final name = user.fullName.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromARGB(255, 12, 58, 96), Color.fromARGB(255, 6, 46, 92)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 40,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Navigator.canPop(context)
                    ? const BackButton(color: Colors.white)
                    : null,
              ),
            ),
            CircleAvatar(
              radius: 52,
              backgroundColor: Colors.white24,
              child: CircleAvatar(
                radius: 46,
                backgroundColor: Colors.white,
                child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 36,
                        color: _indigo,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 14),
            Text(name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(user.email, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            Chip(
              avatar: const Icon(Icons.school, size: 18, color: Color.fromARGB(255, 11, 80, 114)),
              label: Text(user.role),
              backgroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
          ],
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FA),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: StreamBuilder<UserModel?>(
            stream: AuthService().profile(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final user = snapshot.data;
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (user != null) _header(context, user),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (user == null)
                          const Text('Profil introuvable')
                        else
                          _tile(Icons.edit, 'Modifier le nom', user.fullName,
                              const Color.fromARGB(255, 12, 51, 96),
                              onTap: () => _editName(context, user.fullName)),
                        _tile(Icons.logout, 'Se déconnecter',
                            'Quitter votre session', const Color.fromARGB(255, 82, 140, 255),
                            onTap: () => _logout(context)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}