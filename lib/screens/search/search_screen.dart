import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  final String collectionName;
  final String title;

  const SearchScreen({
    super.key,
    required this.collectionName,
    required this.title,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  String searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Rechercher un objet...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),

            const SizedBox(height: 20),
            Expanded(
  child: StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection(widget.collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (snapshot.hasError) {
        return const Center(
          child: Text("Une erreur est survenue."),
        );
      }

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Center(
          child: Text("Aucun objet trouvé."),
        );
      }

      final documents = snapshot.data!.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;

        final title =
            (data['title'] ?? '').toString().toLowerCase();

        final description =
            (data['description'] ?? '').toString().toLowerCase();

        return title.contains(searchText) ||
            description.contains(searchText);
      }).toList();

      if (documents.isEmpty) {
        return const Center(
          child: Text("Aucun résultat."),
        );
      }

      return ListView.builder(
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final item =
              documents[index].data() as Map<String, dynamic>;
              return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: item['imageUrl'] != null &&
                      item['imageUrl'].toString().isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item['imageUrl'],
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(
                      Icons.image_not_supported,
                      size: 40,
                    ),
              title: Text(
                item['title'] ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['description'] ?? ''),
                  const SizedBox(height: 4),
                  Text(
                    item['location'] ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigation vers la page détail
              },
            ),
          );
        },
      );
    },
  ),
),
          ],
        ),
      ),
    );
  }
}