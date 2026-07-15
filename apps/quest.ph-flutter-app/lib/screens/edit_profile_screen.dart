import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:quest_ph_app/providers/user_provider.dart'; // Import UserProvider

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userProfileService = UserProfileService();
  late Future<UserProfile?> _userProfileFuture;

  final _displayNameController = TextEditingController();
  final _taglineController = TextEditingController();
  final _aboutMeController = TextEditingController();
  final _skillsController = TextEditingController();
  List<String> _skills = [];
  String? _profilePictureUrl;
  Uint8List? _imageBytes;
  String? _imageName;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      _userProfileFuture = _userProfileService.getUserProfile(userId);
      _userProfileFuture.then((profile) {
        if (profile != null) {
          _displayNameController.text = profile.displayName;
          _taglineController.text = profile.tagline;
          _aboutMeController.text = profile.aboutMe;
          setState(() {
            _skills = List<String>.from(profile.skills);
            _profilePictureUrl = profile.profilePictureUrl;
          });
        }
      });
    } else {
      _userProfileFuture = Future.value(null);
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = pickedFile.name;
      });
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _taglineController.dispose();
    _aboutMeController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _addSkill() {
    if (_skillsController.text.isNotEmpty && !_skills.contains(_skillsController.text)) {
      setState(() {
        _skills.add(_skillsController.text);
        _skillsController.clear();
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Not logged in.')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      try {
        String? newProfilePictureUrl;
        if (_imageBytes != null && _imageName != null) {
          newProfilePictureUrl = await _userProfileService.uploadProfilePicture(userId, _imageBytes!, _imageName!);
        }

        final updates = {
          'displayName': _displayNameController.text,
          'tagline': _taglineController.text,
          'aboutMe': _aboutMeController.text,
          'skills': _skills,
          'updatedAt': FieldValue.serverTimestamp(),
          if (newProfilePictureUrl != null) 'profilePictureUrl': newProfilePictureUrl,
        };

        final updatedProfile = await _userProfileService.updateUserProfile(userId, updates);

        // Explicitly update the UserProvider with the updated profile
        if (updatedProfile != null) {
          Provider.of<UserProvider>(context, listen: false).setUserProfile(updatedProfile);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        Navigator.pop(context, true); // Pop and signal that a change was made
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  ImageProvider? _getProfileImageProvider() {
    if (_imageBytes != null) {
      return MemoryImage(_imageBytes!);
    }
    if (_profilePictureUrl != null && _profilePictureUrl!.isNotEmpty) {
      return NetworkImage(_profilePictureUrl!);
    }
    return null;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : IconButton(
                    icon: const Icon(Icons.save),
                    onPressed: _saveProfile,
                    tooltip: 'Save Profile',
                  ),
          ),
        ],
      ),
      body: FutureBuilder<UserProfile?>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Could not load profile.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: _getProfileImageProvider(),
                          child: _getProfileImageProvider() == null
                              ? const Icon(Icons.person, size: 60)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Theme.of(context).primaryColor,
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, color: Colors.white),
                              onPressed: _pickImage,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'Display Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a display name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _taglineController,
                    decoration: const InputDecoration(
                      labelText: 'Tagline / Headline',
                      border: OutlineInputBorder(),
                    ),
                     validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a tagline';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _aboutMeController,
                    decoration: const InputDecoration(
                      labelText: 'About Me',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 5,
                    textAlignVertical: TextAlignVertical.top,
                     validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please tell us something about yourself';
                      }
                      return null;
                    },
                  ),
                  if (snapshot.data?.userRole == UserRole.freelancer)
                    ...[ // This is a list of widgets
                      const SizedBox(height: 24),
                      Text('Skills', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: _skills.map((skill) => Chip(
                          label: Text(skill),
                          onDeleted: () => _removeSkill(skill),
                        )).toList(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _skillsController,
                              decoration: const InputDecoration(
                                labelText: 'Add a skill',
                                border: OutlineInputBorder(),
                              ),
                              onFieldSubmitted: (_) => _addSkill(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: _addSkill,
                            tooltip: 'Add Skill',
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}