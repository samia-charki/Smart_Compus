import 'package:flutter/material.dart';

import '../models/lost_item_model.dart';
import '../services/firestore_service.dart';
import 'lost_form.dart';
import 'found_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService service = FirestoreService();

  int selectedIndex = 0;

  final Color primaryColor = const Color(0xFF3157D5);
  final Color backgroundColor = const Color(0xFFF4F6FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: const Color(0xFF3157D5),
        foregroundColor: Colors.white,
        elevation: 0,

        title: const Row(
          children: [
            Icon(Icons.school_rounded, size: 27),
            SizedBox(width: 10),
            Text(
              'Smart Campus',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 15, 22, 30),

              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF3157D5),
                    Color(0xFF6385F5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    'Bienvenue sur Smart Campus 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Votre espace intelligent pour retrouver les objets perdus et signaler les objets trouvés.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 22),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ensemble, facilitons la récupération des objets sur le campus.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ACTION TITLE
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Que souhaitez-vous faire ?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202B45),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // ACTION CARDS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [

                  Expanded(
                    child: actionCard(
                      'Objet perdu',
                      'Déclarer un objet perdu',
                      Icons.search_rounded,
                      const Color(0xFF3157D5),
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LostForm(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: actionCard(
                      'Objet trouvé',
                      'Déclarer un objet trouvé',
                      Icons.inventory_2_outlined,
                      const Color(0xFF8B5CF6),
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FoundForm(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // LOST ITEMS
            sectionTitle(
              'Objets récemment perdus',
              Icons.search_rounded,
              const Color(0xFF3157D5),
            ),

            const SizedBox(height: 12),

            StreamBuilder<List<LostItem>>(
              stream: service.getLostItems(),
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Erreur de chargement'),
                  );
                }

                final items = snapshot.data ?? [];

                if (items.isEmpty) {
                  return emptyState(
                    'Aucun objet perdu pour le moment.',
                    Icons.search_off_rounded,
                  );
                }

                return Column(
                  children: items.map((item) {
                    return itemCard(
                      item,
                      const Color(0xFF3157D5),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 28),

            // FOUND ITEMS
            sectionTitle(
              'Objets récemment trouvés',
              Icons.inventory_2_outlined,
              const Color(0xFF8B5CF6),
            ),

            const SizedBox(height: 12),

            StreamBuilder<List<LostItem>>(
              stream: service.getFoundItems(),
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Erreur de chargement'),
                  );
                }

                final items = snapshot.data ?? [];

                if (items.isEmpty) {
                  return emptyState(
                    'Aucun objet trouvé pour le moment.',
                    Icons.inventory_2_outlined,
                  );
                }

                return Column(
                  children: items.map((item) {
                    return itemCard(
                      item,
                      const Color(0xFF8B5CF6),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 30),

            // FOOTER
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: Colors.grey.shade400,
                    size: 27,
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Smart Campus • Lost & Found',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // ACTION CARD
  Widget actionCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),

      child: Container(
        padding: const EdgeInsets.all(17),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF202B45),
              ),
            ),

            const SizedBox(height: 7),

            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 12),

            Icon(
              Icons.arrow_forward_rounded,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // SECTION TITLE
  Widget sectionTitle(
    String title,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202B45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget emptyState(String message, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 35,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ITEM CARD
  Widget itemCard(LostItem item, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),

        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withValues(alpha: 0.10),
          child: Icon(
            Icons.inventory_2_outlined,
            color: color,
            size: 23,
          ),
        ),

        title: Text(
          item.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF202B45),
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: color,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.location,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),

              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),

        isThreeLine: true,
      ),
    );
  }
}