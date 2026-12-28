import 'package:flutter/material.dart';
import '../models/contact_model.dart';
import '../services/contact_service.dart';

class ContactProvider extends ChangeNotifier {
  final ContactService _contactService = ContactService();

  Future<void> sendContactRequest(ContactModel contact) async {
    await _contactService.sendContactRequest(contact);
    notifyListeners();
  }

  Future<void> updateStatus(String documentId, String status) async {
    await _contactService.updateStatus(documentId, status);
    notifyListeners();
  }

  Future<void> deleteRequest(String documentId) async {
    await _contactService.deleteRequest(documentId);
    notifyListeners();
  }
}