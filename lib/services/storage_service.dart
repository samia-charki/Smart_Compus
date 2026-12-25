import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {

  final FirebaseStorage storage = FirebaseStorage.instance;

  Future<String> uploadItemImage(
      File image,
      String itemType,
  ) async {

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    final ref = storage.ref().child('$itemType/$fileName');

    await ref.putFile(image);

    return await ref.getDownloadURL();
  }

  Future<void> deleteItemImage(String imageUrl) async {
    await storage.refFromURL(imageUrl).delete();
  }
}