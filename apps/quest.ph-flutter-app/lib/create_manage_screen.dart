import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/screens/job_details_screen.dart';
import 'package:quest_ph_app/screens/my_applications_screen.dart';

import 'package:quest_ph_app/screens/create_job_screen.dart';
import 'package:quest_ph_app/services/job_service.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateManageScreen extends StatefulWidget {
  const CreateManageScreen({super.key});

  @override
  State<CreateManageScreen> createState() => _CreateManageScreenState();
}

class _CreateManageScreenState extends State<CreateManageScreen> {
  final GlobalKey<_MyPostedJobsDashboardState> _dashboardKey = GlobalKey();

  void _refreshJobs() {
    _dashboardKey.currentState?.refreshJobs();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create / Manage'),
      ),
      body: userProvider.userRole == UserRole.client
          ? Column(
              children: [
                _PostNewJobForm(onJobPosted: _refreshJobs),
                Expanded(child: _MyPostedJobsDashboard(key: _dashboardKey)),
              ],
            )
          : const MyApplicationsScreen(),
    );
  }
}

class _PostNewJobForm extends StatelessWidget {
  final VoidCallback onJobPosted;

  const _PostNewJobForm({required this.onJobPosted});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Post a New Job',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateJobScreen(onJobCreated: onJobPosted),
                ),
              );
            },
            child: const Text('Create New Job Posting'),
          ),
        ],
      ),
    );
  }
}



class _MyPostedJobsDashboard extends StatefulWidget {
  const _MyPostedJobsDashboard({super.key});

  @override
  State<_MyPostedJobsDashboard> createState() => _MyPostedJobsDashboardState();
}

class _MyPostedJobsDashboardState extends State<_MyPostedJobsDashboard> {
  final JobService _jobService = JobService();
  late Future<List<Job>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = _jobService.getJobs(userId: FirebaseAuth.instance.currentUser!.uid);
  }

  void refreshJobs() {
    setState(() {
      _jobsFuture = _jobService.getJobs(userId: FirebaseAuth.instance.currentUser!.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'My Posted Jobs',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Job>>(
            future: _jobsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No jobs posted yet.'));
              }

              final jobs = snapshot.data!;
              return ListView.builder(
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: ListTile(
                      title: Text(job.title),
                      subtitle: Text('Status: ${job.status}'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JobDetailsScreen(job: job),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('View Details'),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JobDetailsScreen(job: job),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}