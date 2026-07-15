import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:quest_ph_app/models/portfolio_item.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddEditPortfolioScreen extends StatefulWidget {
  final PortfolioItem? portfolioItem;

  const AddEditPortfolioScreen({super.key, this.portfolioItem});

  @override
  State<AddEditPortfolioScreen> createState() => _AddEditPortfolioScreenState();
}

class _AddEditPortfolioScreenState extends State<AddEditPortfolioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _linkController = TextEditingController();
  
  Uint8List? _imageBytes;
  String? _imageName;
  String? _existingImageUrl;
  bool _isLoading = false;
  
  final UserProfileService _userProfileService = UserProfileService();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.portfolioItem != null) {
      _titleController.text = widget.portfolioItem!.title;
      _descriptionController.text = widget.portfolioItem!.description ?? '';
      _linkController.text = widget.portfolioItem!.link ?? '';
      _existingImageUrl = widget.portfolioItem!.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageName = image.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _savePortfolioItem() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        String? imageUrl = _existingImageUrl;

        if (_imageBytes != null && _imageName != null) {
          final userId = FirebaseAuth.instance.currentUser!.uid;
          imageUrl = await _userProfileService.uploadPortfolioImage(
            userId,
            _imageBytes!,
            '${DateTime.now().millisecondsSinceEpoch}_$_imageName', // Unique name
          );
        }

        final portfolioItem = PortfolioItem(
          id: widget.portfolioItem?.id ?? '',
          title: _titleController.text,
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          link: _linkController.text.isEmpty ? null : _linkController.text,
          imageUrl: imageUrl,
        );

        if (widget.portfolioItem == null) {
          await _userProfileService.addPortfolioItem(portfolioItem);
        } else {
          await _userProfileService.updatePortfolioItem(portfolioItem);
        }

        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving portfolio item: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.portfolioItem == null ? 'Add Project' : 'Edit Project'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[400]!),
                          image: _imageBytes != null
                              ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
                              : (_existingImageUrl != null
                                  ? DecorationImage(image: NetworkImage(_existingImageUrl!), fit: BoxFit.cover)
                                  : null),
                        ),
                        child: _imageBytes == null && _existingImageUrl == null
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                                  Text('Add Cover Image', style: TextStyle(color: Colors.grey)),
                                ],
                              )
                            : null,
                      ),
                    ),
                    if (_imageBytes != null || _existingImageUrl != null)
                      TextButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.edit),
                        label: const Text('Change Image'),
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Project Title'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter a title' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _linkController,
                      decoration: const InputDecoration(labelText: 'Project Link (URL)'),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                         if (value != null && value.isNotEmpty) {
                           final uri = Uri.tryParse(value);
                           if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                             return 'Please enter a valid URL (e.g., https://example.com)';
                           }
                         }
                         return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Description (Optional)'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _savePortfolioItem,
                      child: const Text('Save Project'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
