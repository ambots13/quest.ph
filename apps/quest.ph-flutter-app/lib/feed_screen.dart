import 'package:quest_ph_app/services/job_service.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/freelancer_card.dart';
import 'package:quest_ph_app/job_card.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quest_ph_app/models/job.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final JobService _jobService = JobService();
  final UserProfileService _userProfileService = UserProfileService();
  late Future<List<Job>> _jobsFuture;
  late Future<List<UserProfile>> _freelancersFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = _jobService.getJobs();
    _freelancersFuture = _userProfileService.getFreelancers();
  }

  void _refreshFeeds() {
    setState(() {
      _jobsFuture = _jobService.getJobs();
      _freelancersFuture = _userProfileService.getFreelancers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('For You'),
      ),
      body: userProvider.userRole == UserRole.freelancer
          ? _buildJobsList()
          : _buildFreelancersList(),
    );
  }

  Widget _buildJobsList() {
    return FutureBuilder<List<Job>>(
      future: _jobsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No jobs available.'));
        }

        final jobs = snapshot.data!;
        return ListView.builder(
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            return JobCard(job: job);
          },
        );
      },
    );
  }

  Widget _buildFreelancersList() {
    return FutureBuilder<List<UserProfile>>(
      future: _freelancersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No freelancers available.'));
        }

        final freelancers = snapshot.data!;
        return ListView.builder(
          itemCount: freelancers.length,
          itemBuilder: (context, index) {
            final freelancer = freelancers[index];
            return FreelancerCard(freelancer: freelancer);
          },
        );
      },
    );
  }
}
