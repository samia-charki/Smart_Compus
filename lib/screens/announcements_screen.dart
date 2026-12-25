import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/lost_item_model.dart';
import '../services/firestore_service.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6FB),

        appBar: AppBar(
          title: const Text(
            'Annonces',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFF3157D5),

          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(Icons.search),
                text: 'Objets perdus',
              ),
              Tab(
                icon: Icon(Icons.volunteer_activism),
                text: 'Objets trouvés',
              ),
            ],
          ),
        ),

        body: TabBarView(
          children: [

            // LOST ITEMS
            StreamBuilder<List<LostItem>>(
              stream: firestoreService.getLostItems(),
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
                    child: Text(
                      'Aucun objet perdu pour le moment',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return ItemCard(item: items[index]);
                  },
                );
              },
            ),

            // FOUND ITEMS
            StreamBuilder<List<LostItem>>(
              stream: firestoreService.getFoundItems(),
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
                    child: Text(
                      'Aucun objet trouvé pour le moment',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return ItemCard(item: items[index]);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =================================
// ITEM CARD
// =================================

class ItemCard extends StatelessWidget {
  final LostItem item;

  const ItemCard({
    super.key,
    required this.item,
  });

  // DISPLAY BASE64 OR OLD IMAGE URL
  Widget displayImage() {
    if (item.imageUrl == null || item.imageUrl!.isEmpty) {
      return imagePlaceholder();
    }

    final imageData = item.imageUrl!;

    // OLD IMAGE URL
    if (imageData.startsWith('http://') ||
        imageData.startsWith('https://')) {
      return Image.network(
        imageData,
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return imagePlaceholder();
        },
      );
    }

    // NEW BASE64 IMAGE
    try {
      return Image.memory(
        base64Decode(imageData),
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return imagePlaceholder();
        },
      );
    } catch (e) {
      return imagePlaceholder();
    }
  }

  // IMAGE PLACEHOLDER
  Widget imagePlaceholder() {
    return Container(
      height: 150,
      width: double.infinity,
      color: const Color(0xFFE8ECF5),
      child: const Icon(
        Icons.image_outlined,
        size: 55,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            child: displayImage(),
          ),

          // INFORMATION
          Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF3157D5),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(item.location),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: Color(0xFF3157D5),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.date.day}/${item.date.month}/${item.date.year}',
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.status,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}