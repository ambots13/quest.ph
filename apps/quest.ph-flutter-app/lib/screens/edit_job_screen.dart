import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/services/job_service.dart';

class EditJobScreen extends StatefulWidget {
  final Job job;

  const EditJobScreen({super.key, required this.job});

  @override
  State<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _budgetController;
  late TextEditingController _currencyController;
  late TextEditingController _timelineController;
  late TextEditingController _skillsController;
  late TextEditingController _statusController;
  String? _selectedCategory;

  final JobService _jobService = JobService();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.job.title);
    _descriptionController = TextEditingController(text: widget.job.description);
    _selectedCategory = widget.job.category;
    _budgetController = TextEditingController(text: widget.job.budget.toString());
    _currencyController = TextEditingController(text: widget.job.currency);
    _timelineController = TextEditingController(text: widget.job.timeline);
    _skillsController = TextEditingController(text: widget.job.requiredSkills.join(', '));
    _statusController = TextEditingController(text: widget.job.status);
  }

  Future<void> _updateJob() async {
    if (_formKey.currentState!.validate()) {
      final updatedJob = Job(
        id: widget.job.id,
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory!,
        budget: double.parse(_budgetController.text),
        currency: _currencyController.text,
        timeline: _timelineController.text,
        requiredSkills: _skillsController.text.split(',').map((s) => s.trim()).toList(),
        postedBy: widget.job.postedBy,
        status: _statusController.text,
        createdAt: widget.job.createdAt, // Add createdAt
      );

      try {
        await _jobService.updateJob(updatedJob);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job updated successfully!')),
        );
        Navigator.pop(context); // Go back to previous screen
      } catch (e) {
        print(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update job: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _currencyController.dispose();
    _timelineController.dispose();
    _skillsController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Job'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Job Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a job title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Job Description'),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a job description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  'Web Development',
                  'Mobile Development',
                  'UI/UX Design',
                  'Graphic Design',
                  'Content Writing',
                  'Digital Marketing',
                  'Project Management',
                ].map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _budgetController,
                decoration: const InputDecoration(labelText: 'Budget'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a budget';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _currencyController,
                decoration: const InputDecoration(labelText: 'Currency (e.g., USD)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a currency';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _timelineController,
                decoration: const InputDecoration(labelText: 'Timeline (e.g., 2 weeks)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a timeline';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skillsController,
                decoration: const InputDecoration(labelText: 'Required Skills (comma-separated)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter required skills';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _statusController,
                decoration: const InputDecoration(labelText: 'Status (e.g., open, closed)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a status';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _updateJob,
                child: const Text('Update Job'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}