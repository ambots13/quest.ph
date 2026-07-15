import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/services/job_service.dart';
import 'package:quest_ph_app/job_card.dart';

class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  final JobService _jobService = JobService();
  late Future<List<Job>> _applicationsFuture;

  @override
  void initState() {
    super.initState();
    _applicationsFuture = _jobService.getAppliedJobs();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Job>>(
      future: _applicationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32.0),
              child: Text('You have not applied for any jobs yet.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
          );
        }

        final jobs = snapshot.data!;

        return ListView.builder(
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            return JobCard(
              job: job,
              hasApplied: true,
              onReturn: () {
                setState(() {
                  _applicationsFuture = _jobService.getAppliedJobs();
                });
              },
            );
          },
        );
      },
    );
  }
}
