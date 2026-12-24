import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/lost_item_model.dart';
import '../services/firestore_service.dart';

class FoundForm extends StatefulWidget {
const FoundForm({super.key});

@override
State<FoundForm> createState() => _FoundFormState();
}

class _FoundFormState extends State<FoundForm> {
final _formKey = GlobalKey<FormState>();

final titleController = TextEditingController();
final descriptionController = TextEditingController();
final locationController = TextEditingController();

final FirestoreService firestoreService = FirestoreService();

DateTime selectedDate = DateTime.now();
bool isLoading = false;

Future<void> selectDate() async {
final date = await showDatePicker(
context: context,
initialDate: selectedDate,
firstDate: DateTime(2020),
lastDate: DateTime.now(),
);

if (date != null) {
  setState(() {
    selectedDate = date;
  });
}

}

Future<void> publishFoundItem() async {
if (!_formKey.currentState!.validate()) return;

final user = FirebaseAuth.instance.currentUser;

if (user == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Veuillez vous connecter.'),
    ),
  );
  return;
}

setState(() => isLoading = true);

try {
  final now = DateTime.now();

  final item = LostItem(
    title: titleController.text.trim(),
    description: descriptionController.text.trim(),
    location: locationController.text.trim(),
    date: selectedDate,
    userId: user.uid,
    status: 'Active',
    createdAt: now,
    updatedAt: now,
  );

  await firestoreService.addFoundItem(item);

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Objet trouvé publié avec succès !'),
    ),
  );

  Navigator.pop(context);

} catch (e) {
  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Erreur : $e')),
  );
} finally {
  if (mounted) {
    setState(() => isLoading = false);
  }
}

}

@override
void dispose() {
titleController.dispose();
descriptionController.dispose();
locationController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Déclarer un objet trouvé'),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
TextFormField(
controller: titleController,
decoration: const InputDecoration(
labelText: 'Nom de l’objet',
prefixIcon: Icon(Icons.inventory_2),
border: OutlineInputBorder(),
),
validator: (value) {
if (value == null || value.trim().isEmpty) {
return 'Veuillez saisir le nom de l’objet';
}
return null;
},
),

          const SizedBox(height: 16),

          TextFormField(
            controller: descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description',
              prefixIcon: Icon(Icons.description),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Veuillez saisir une description';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: locationController,
            decoration: const InputDecoration(
              labelText: 'Lieu de découverte',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Veuillez saisir le lieu';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: selectDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              'Date de découverte : ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            ),
          ),

          const SizedBox(height: 25),

          ElevatedButton(
            onPressed: isLoading ? null : publishFoundItem,
            child: isLoading
                ? const CircularProgressIndicator()
                : const Text('Publier l’annonce'),
          ),
        ],
      ),
    ),
  ),
);

}
}