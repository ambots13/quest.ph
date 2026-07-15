import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quest_ph_app/models/work_experience.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';

class AddEditExperienceScreen extends StatefulWidget {
  final WorkExperience? experience;

  const AddEditExperienceScreen({super.key, this.experience});

  @override
  State<AddEditExperienceScreen> createState() => _AddEditExperienceScreenState();
}

class _AddEditExperienceScreenState extends State<AddEditExperienceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  final UserProfileService _userProfileService = UserProfileService();

  @override
  void initState() {
    super.initState();
    if (widget.experience != null) {
      _titleController.text = widget.experience!.title;
      _companyController.text = widget.experience!.company;
      _locationController.text = widget.experience!.location;
      _descriptionController.text = widget.experience!.description ?? '';
      _startDate = widget.experience!.startDate;
      _endDate = widget.experience!.endDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? DateTime.now()),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _saveExperience() async {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a start date')),
        );
        return;
      }
      if (_endDate != null && _startDate!.isAfter(_endDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Start date cannot be after end date')),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final experience = WorkExperience(
          id: widget.experience?.id ?? '', // ID is handled by backend for new items
          title: _titleController.text,
          company: _companyController.text,
          location: _locationController.text,
          startDate: _startDate!,
          endDate: _endDate,
          description: _descriptionController.text,
        );

        if (widget.experience == null) {
          await _userProfileService.addExperience(experience);
        } else {
          await _userProfileService.updateExperience(experience);
        }

        if (mounted) {
          Navigator.pop(context, true); // Return true to indicate success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving experience: $e')),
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
        title: Text(widget.experience == null ? 'Add Experience' : 'Edit Experience'),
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
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Job Title'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter a job title' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _companyController,
                      decoration: const InputDecoration(labelText: 'Company'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter a company name' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Location'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter a location' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Start Date'),
                              child: Text(
                                _startDate != null
                                    ? DateFormat.yMMMd().format(_startDate!)
                                    : 'Select Date',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'End Date'),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _endDate != null
                                        ? DateFormat.yMMMd().format(_endDate!)
                                        : 'Present',
                                  ),
                                  if (_endDate != null)
                                    IconButton(
                                      icon: const Icon(Icons.clear, size: 20),
                                      onPressed: () {
                                        setState(() {
                                          _endDate = null;
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Description (Optional)'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveExperience,
                      child: const Text('Save Experience'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
