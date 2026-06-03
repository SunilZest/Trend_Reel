import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/firestore_service.dart';

class CreateView extends StatefulWidget {
  const CreateView({super.key});

  @override
  State<CreateView> createState() => _CreateViewState();
}

class _CreateViewState extends State<CreateView> {
  final _formKey = GlobalKey<FormState>();
  final _imageUrl = TextEditingController();
  final _caption = TextEditingController();
  final _username = TextEditingController(text: 'demo_creator');
  final _profileImage = TextEditingController(text: 'https://picsum.photos/seed/profile/200');
  bool _saving = false;

  @override
  void dispose() {
    _imageUrl.dispose();
    _caption.dispose();
    _username.dispose();
    _profileImage.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final data = {
      'username': _username.text.trim(),
      'profileImage': _profileImage.text.trim(),
      'imageUrl': _imageUrl.text.trim(),
      'caption': _caption.text.trim(),
      'likes': 0,
      'comments': 0,
      'createdAt': DateTime.now().toUtc(),
    };
    try {
      final svc = Get.find<FirestoreService>();
      await svc.addPostData(data);
      Get.snackbar('Success', 'Post created', snackPosition: SnackPosition.BOTTOM);
      _imageUrl.clear();
      _caption.clear();
    } catch (e) {
      // Surface error and debug print
      // ignore: avoid_print
      print('CreateView: failed to create post: $e');
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _imageUrl,
              decoration: const InputDecoration(labelText: 'Image URL'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _caption,
              decoration: const InputDecoration(labelText: 'Caption'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _username, decoration: const InputDecoration(labelText: 'Username')),
            const SizedBox(height: 12),
            TextFormField(controller: _profileImage, decoration: const InputDecoration(labelText: 'Profile Image URL')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving ? const CircularProgressIndicator() : const Text('Create Post'),
              ),
            )
          ],
        ),
      ),
    );
  }
}

