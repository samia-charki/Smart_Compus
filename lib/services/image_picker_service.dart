import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {

final ImagePicker picker = ImagePicker();

// Pick image from Gallery
Future<File?> pickImageFromGallery() async {

final XFile? image = await picker.pickImage(
  source: ImageSource.gallery,
);

if (image == null) {
  return null;
}

return File(image.path);

}

// Take photo using Camera
Future<File?> pickImageFromCamera() async {

final XFile? image = await picker.pickImage(
  source: ImageSource.camera,
);

if (image == null) {
  return null;
}

return File(image.path);

}
}