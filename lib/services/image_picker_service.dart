import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {
  final ImagePicker picker = ImagePicker();

  Future<File?> pickImageFromGallery() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 50,
    );

    if (image == null) return null;

    return File(image.path);
  }

  Future<File?> pickImageFromCamera() async {
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
      imageQuality: 50,
    );

    if (image == null) return null;

    return File(image.path);
  }
}