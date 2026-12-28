import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../models/contact_model.dart';
import '../../providers/contact_provider.dart';

class ContactScreen extends StatefulWidget {
  final String itemId;
  final String itemType;
  final String senderId;
  final String receiverId;

  const ContactScreen({
    super.key,
    required this.itemId,
    required this.itemType,
    required this.senderId,
    required this.receiverId,
  });

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _messageController,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: "Votre message",
                  hintText: "Écrivez votre message...",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Veuillez saisir un message";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),
SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: () async {
      if (!_formKey.currentState!.validate()) {
        return;
      }

      final contact = ContactModel(
        id: '',
        itemId: widget.itemId,
        itemType: widget.itemType,
        senderId: widget.senderId,
        receiverId: widget.receiverId,
        message: _messageController.text.trim(),
        status: 'pending',
        createdAt: Timestamp.now(),
      );

      await context
          .read<ContactProvider>()
          .sendContactRequest(contact);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Demande envoyée avec succès."),
        ),
      );

      Navigator.pop(context);
    },
    child: const Text("Envoyer"),
  ),
),
],
          ),
        ),
      ),
    );
  }
}