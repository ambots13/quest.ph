import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:provider/provider.dart'; // Import Provider

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userProfileService = UserProfileService();

  final _displayNameController = TextEditingController();
  final _taglineController = TextEditingController();
  final _aboutMeController = TextEditingController();
  final _skillsController = TextEditingController();
  List<String> _skills = [];
  UserRole _userRole = UserRole.client; // Default role

  bool _isLoading = false;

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

  Future<void> _createProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Not logged in.')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      try {
        final newProfile = UserProfile(
          uid: user.uid,
          email: user.email ?? '',
          displayName: _displayNameController.text,
          userRole: _userRole,
          tagline: _taglineController.text,
          aboutMe: _aboutMeController.text,
          skills: _skills,
          // Initialize other fields with default/empty values
          profilePictureUrl: null, // Initialize to null
          portfolioLink: '',
          experienceHistory: [],
          educationHistory: [],
          hourlyRate: 0,
          currency: '',
          availability: '',
        );
        await _userProfileService.createUserProfile(newProfile);

        // Explicitly update the UserProvider with the new profile
        Provider.of<UserProvider>(context, listen: false).setUserProfile(newProfile);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile created successfully!')), 
        );
        // Navigate to the main app screen, replacing the setup screen
        Navigator.of(context).pushReplacementNamed('/shell');

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create profile: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Your Profile'),
        automaticallyImplyLeading: false, // No back button
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : IconButton(
                    icon: const Icon(Icons.save),
                    onPressed: _createProfile,
                    tooltip: 'Save Profile',
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome! Let\'s get your profile set up.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              // Role Selection
              Text('I am a...', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              SegmentedButton<UserRole>(
                segments: const <ButtonSegment<UserRole>>[
                  ButtonSegment<UserRole>(
                      value: UserRole.client, label: Text('Client'), icon: Icon(Icons.business_center)),
                  ButtonSegment<UserRole>(
                      value: UserRole.freelancer, label: Text('Freelancer'), icon: Icon(Icons.person_pin_circle)),
                ],
                selected: <UserRole>{_userRole},
                onSelectionChanged: (Set<UserRole> newSelection) {
                  setState(() {
                    _userRole = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _displayNameController,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., John Doe',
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
                  hintText: 'e.g., Senior Flutter Developer | Project Manager',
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
                  hintText: 'Tell us a bit about your professional background, what you do, and what you are looking for.',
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
              if (_userRole == UserRole.freelancer) ...[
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
      ),
    );
  }
}