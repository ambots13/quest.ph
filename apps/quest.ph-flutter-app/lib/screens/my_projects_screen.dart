import 'package:flutter/material.dart';
import 'package:quest_ph_app/services/project_service.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/job_card.dart'; // Corrected import path

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  final ProjectService _projectService = ProjectService();
  late Future<List<Job>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = _projectService.getMyProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: FutureBuilder<List<Job>>(
        future: _projectsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('You have no projects yet.'));
          }

          final projects = snapshot.data!;

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              return JobCard(job: projects[index], isProjectView: true);
            },
          );
        },
      ),
    );
  }
}
