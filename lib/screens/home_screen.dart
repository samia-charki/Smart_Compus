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

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF5F6FA),

  appBar: AppBar(
    backgroundColor: const Color(0xFF182848),
    foregroundColor: Colors.white,
    elevation: 0,
    title: const Text(
      'Smart Campus',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    actions: [
      IconButton(
        onPressed: () {},
        icon: const Icon(Icons.notifications_none),
      ),
    ],
  ),

  body: SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // HEADER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF182848),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Bienvenue sur Smart Campus 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Retrouvez facilement vos objets perdus.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // ACTIONS
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Que souhaitez-vous faire ?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 15),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [

              Expanded(
                child: actionCard(
                  'Objet perdu',
                  'Déclarer un objet perdu',
                  Icons.search,
                  const Color(0xFF5B6CFF),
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

              const SizedBox(width: 15),

              Expanded(
                child: actionCard(
                  'Objet trouvé',
                  'Déclarer un objet trouvé',
                  Icons.inventory_2,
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
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Objets récemment perdus',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),

        StreamBuilder<List<LostItem>>(
          stream: service.getLostItems(),
          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('Erreur de chargement'),
              );
            }

            final items = snapshot.data ?? [];

            if (items.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Aucun objet perdu pour le moment.'),
                ),
              );
            }

            return Column(
              children: items.map((item) {
                return itemCard(item, Colors.blue);
              }).toList(),
            );
          },
        ),

        const SizedBox(height: 25),

        // FOUND ITEMS
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Objets récemment trouvés',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),

        StreamBuilder<List<LostItem>>(
          stream: service.getFoundItems(),
          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('Erreur de chargement'),
              );
            }

            final items = snapshot.data ?? [];

            if (items.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Aucun objet trouvé pour le moment.'),
                ),
              );
            }

            return Column(
              children: items.map((item) {
                return itemCard(item, Colors.purple);
              }).toList(),
            );
          },
        ),

        const SizedBox(height: 30),
      ],
    ),
  ),
);

}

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
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(20),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(alpha: 0.05),
blurRadius: 10,
offset: const Offset(0, 4),
),
],
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Icon(icon, color: color, size: 35),
const SizedBox(height: 12),
Text(
title,
style: const TextStyle(
fontWeight: FontWeight.bold,
fontSize: 16,
),
),
const SizedBox(height: 6),
Text(
subtitle,
style: const TextStyle(
color: Colors.grey,
fontSize: 12,
),
),
],
),
),
);
}

Widget itemCard(LostItem item, Color color) {
return Card(
margin: const EdgeInsets.symmetric(
horizontal: 20,
vertical: 6,
),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
child: ListTile(
leading: CircleAvatar(
backgroundColor: color.withValues(alpha: 0.1),
child: Icon(Icons.inventory_2, color: color),
),
title: Text(
item.title,
style: const TextStyle(fontWeight: FontWeight.bold),
),
subtitle: Text(
'${item.location}\n${item.description}',
maxLines: 2,
overflow: TextOverflow.ellipsis,
),
isThreeLine: true,
),
);
}
}