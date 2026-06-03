import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';

class AddReelView extends StatefulWidget {
  const AddReelView({super.key});

  @override
  State<AddReelView> createState() => _AddReelViewState();
}

class _AddReelViewState extends State<AddReelView> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _profileImage = TextEditingController();
  final _videoUrl = TextEditingController();
  final _caption = TextEditingController();
  final _title = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _username.dispose();
    _profileImage.dispose();
    _videoUrl.dispose();
    _caption.dispose();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final data = {
      'username': _username.text.trim(),
      'profileImage': _profileImage.text.trim(),
      'videoUrl': _videoUrl.text.trim(),
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'caption': _caption.text.trim(),
      'likes': 0,
      'comments': 0,
      'createdAt': DateTime.now().toUtc(),
    };
    try {
      // FirestoreService registered in main.dart
      final svc = Get.find<FirestoreService>();
      await svc.addReelData(data);
      if (mounted) {
        Get.snackbar('Success', 'Reel added', snackPosition: SnackPosition.BOTTOM);
        Navigator.of(context).pop();
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      _videoUrl.text = file.path;
      setState(() {});
    }
  }

  bool _isValidVideoUrl(String? v) {
    if (v == null || v.trim().isEmpty) return false;
    final s = v.trim().toLowerCase();
    // allow local file paths
    if (s.startsWith('/') || s.startsWith('file://')) return true;
    // basic http(s) video link check
    if (s.startsWith('http')) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Demo Reel')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _username,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _profileImage,
                  decoration: const InputDecoration(labelText: 'Profile Image URL'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _videoUrl,
                        decoration: const InputDecoration(labelText: 'Video path or URL'),
                        validator: (v) => _isValidVideoUrl(v) ? null : 'Enter a valid video path or URL',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _pickVideo,
                      icon: const Icon(Icons.video_library),
                      label: const Text('Pick'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _caption,
                  decoration: const InputDecoration(labelText: 'Caption'),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving ? const CircularProgressIndicator() : const Text('Add Reel'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
