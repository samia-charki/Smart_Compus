import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/lost_item_model.dart';
import '../services/firestore_service.dart';
import '../services/image_picker_service.dart';
import '../services/storage_service.dart';

class LostForm extends StatefulWidget {
  const LostForm({super.key});

  @override
  State<LostForm> createState() => _LostFormState();
}

class _LostFormState extends State<LostForm> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  final FirestoreService firestoreService = FirestoreService();

  final ImagePickerService imagePickerService =
      ImagePickerService();

  final StorageService storageService = StorageService();

  File? selectedImage;

  DateTime selectedDate = DateTime.now();

  bool isLoading = false;

  final Color primaryColor = const Color(0xFF3157D5);

  // =================================
  // SELECT DATE
  // =================================

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // =================================
  // PICK IMAGE FROM GALLERY
  // =================================

  Future<void> pickImageFromGallery() async {
    final image =
        await imagePickerService.pickImageFromGallery();

    if (image != null && mounted) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  // =================================
  // PICK IMAGE FROM CAMERA
  // =================================

  Future<void> pickImageFromCamera() async {
    final image =
        await imagePickerService.pickImageFromCamera();

    if (image != null && mounted) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  // =================================
  // SHOW IMAGE OPTIONS
  // =================================

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(
                  Icons.photo_library,
                  color: primaryColor,
                ),
                title: const Text(
                  'Choisir depuis la galerie',
                ),
                onTap: () {
                  Navigator.pop(context);
                  pickImageFromGallery();
                },
              ),

              ListTile(
                leading: Icon(
                  Icons.camera_alt,
                  color: primaryColor,
                ),
                title: const Text(
                  'Prendre une photo',
                ),
                onTap: () {
                  Navigator.pop(context);
                  pickImageFromCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // =================================
  // DELETE SELECTED IMAGE
  // =================================

  void removeSelectedImage() {
    setState(() {
      selectedImage = null;
    });
  }

  // =================================
  // PUBLISH LOST ITEM
  // =================================

  Future<void> publishLostItem() async {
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

      String? imageUrl;

      // Upload image if selected
      if (selectedImage != null) {
        imageUrl = await storageService.uploadItemImage(
          selectedImage!,
          'lost',
        );
      }

      final item = LostItem(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        location: locationController.text.trim(),
        date: selectedDate,
        userId: user.uid,
        status: 'Active',
        createdAt: now,
        updatedAt: now,
        imageUrl: imageUrl,
      );

      await firestoreService.addLostItem(item);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Annonce publiée avec succès !',
          ),
        ),
      );

      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // =================================
  // DISPOSE
  // =================================

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();

    super.dispose();
  }

  // =================================
  // INPUT DECORATION
  // =================================

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: primaryColor,
      ),
      filled: true,
      fillColor: const Color(0xFFF5F7FC),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5E9F2),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
    );
  }

  // =================================
  // BUILD
  // =================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      appBar: AppBar(
        title: const Text(
          'Objet perdu',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // HEADER

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF3157D5),
                    Color(0xFF6385F5),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(
                    Icons.search,
                    color: Colors.white,
                    size: 38,
                  ),

                  SizedBox(height: 14),

                  Text(
                    'Vous avez perdu un objet ?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Remplissez les informations ci-dessous pour publier votre annonce et faciliter la recherche.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Informations de l’objet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202B45),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Veuillez renseigner les détails de votre objet.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 20),

            // FORM CARD

            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha:0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // IMAGE SECTION

                    const Text(
                      'Photo de l’objet',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: showImageOptions,

                      child: Container(
                        width: double.infinity,
                        height: 180,

                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFE5E9F2),
                          ),
                        ),

                        child: selectedImage != null

                            ? ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(14),

                                child: Image.file(
                                  selectedImage!,
                                  width: double.infinity,
                                  height: 180,
                                  fit: BoxFit.cover,
                                ),
                              )

                            : Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,

                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 40,
                                    color: primaryColor,
                                  ),

                                  const SizedBox(height: 10),

                                  const Text(
                                    'Ajouter une photo',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  const Text(
                                    'Galerie ou caméra',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    if (selectedImage != null)
                      Align(
                        alignment: Alignment.centerRight,

                        child: TextButton.icon(
                          onPressed: removeSelectedImage,

                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),

                          label: const Text(
                            'Supprimer la photo',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 22),

                    // TITLE

                    const Text(
                      'Nom de l’objet',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      controller: titleController,

                      decoration: inputDecoration(
                        label: 'Nom de l’objet',
                        hint: 'Ex : Téléphone, portefeuille...',
                        icon: Icons.inventory_2_outlined,
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Veuillez saisir le nom de l’objet';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // DESCRIPTION

                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      controller: descriptionController,
                      maxLines: 4,

                      decoration: inputDecoration(
                        label: 'Description',
                        hint: 'Décrivez votre objet...',
                        icon: Icons.description_outlined,
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Veuillez saisir une description';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // LOCATION

                    const Text(
                      'Lieu de perte',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextFormField(
                      controller: locationController,

                      decoration: inputDecoration(
                        label: 'Lieu de perte',
                        hint: 'Ex : Faculté, bibliothèque...',
                        icon: Icons.location_on_outlined,
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Veuillez saisir le lieu';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // DATE

                    const Text(
                      'Date de perte',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    InkWell(
                      onTap: selectDate,
                      borderRadius: BorderRadius.circular(14),

                      child: Container(
                        padding: const EdgeInsets.all(17),

                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FC),
                          borderRadius: BorderRadius.circular(14),

                          border: Border.all(
                            color: const Color(0xFFE5E9F2),
                          ),
                        ),

                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_month_outlined,
                              color: primaryColor,
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',

                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            Icon(
                              Icons.edit_calendar_outlined,
                              color: primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // PUBLISH BUTTON

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton(
                        onPressed:
                            isLoading ? null : publishLostItem,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),

                        child: isLoading

                            ? const SizedBox(
                                height: 23,
                                width: 23,

                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )

                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,

                                children: [
                                  Icon(Icons.publish),

                                  SizedBox(width: 10),

                                  Text(
                                    'Publier l’annonce',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Smart Campus • Lost & Found',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}