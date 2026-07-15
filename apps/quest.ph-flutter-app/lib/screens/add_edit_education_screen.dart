import 'package:flutter/material.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddEditEducationScreen extends StatefulWidget {
  final Map<String, String>? educationItem;
  final int? index;

  const AddEditEducationScreen({super.key, this.educationItem, this.index});

  @override
  State<AddEditEducationScreen> createState() => _AddEditEducationScreenState();
}

class _AddEditEducationScreenState extends State<AddEditEducationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _degreeController = TextEditingController();
  final _institutionController = TextEditingController();
  final _datesController = TextEditingController();
  bool _isLoading = false;
  final UserProfileService _userProfileService = UserProfileService();

  @override
  void initState() {
    super.initState();
    if (widget.educationItem != null) {
      _degreeController.text = widget.educationItem!['degree'] ?? '';
      _institutionController.text = widget.educationItem!['institution'] ?? '';
      _datesController.text = widget.educationItem!['dates'] ?? '';
    }
  }

  @override
  void dispose() {
    _degreeController.dispose();
    _institutionController.dispose();
    _datesController.dispose();
    super.dispose();
  }

  Future<void> _saveEducation() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final userId = FirebaseAuth.instance.currentUser!.uid;
        final educationItem = {
          'degree': _degreeController.text,
          'institution': _institutionController.text,
          'dates': _datesController.text,
        };

        if (widget.index != null) {
          await _userProfileService.updateEducation(userId, widget.index!, educationItem);
        } else {
          await _userProfileService.addEducation(userId, educationItem);
        }

        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving education: $e')),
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
        title: Text(widget.educationItem == null ? 'Add Education' : 'Edit Education'),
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
                    TextFormField(
                      controller: _degreeController,
                      decoration: const InputDecoration(labelText: 'Degree/Certificate'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter a degree or certificate' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _institutionController,
                      decoration: const InputDecoration(labelText: 'Institution'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter an institution' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _datesController,
                      decoration: const InputDecoration(labelText: 'Dates (e.g., 2018 - 2022)'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter dates' : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveEducation,
                      child: const Text('Save Education'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
