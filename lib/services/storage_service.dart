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

    final reference = storage
        .ref()
        .child('$itemType/$fileName');

    final uploadTask = await reference.putFile(image);

    final imageUrl = await uploadTask.ref.getDownloadURL();

    return imageUrl;
  }

  Future<void> deleteItemImage(String imageUrl) async {
    await storage.refFromURL(imageUrl).delete();
  }
}