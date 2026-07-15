import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/screens/job_details_screen.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';

class JobCard extends StatefulWidget {
  final Job job;
  final bool hasApplied;
  final bool isProjectView;
  final VoidCallback? onReturn;

  const JobCard({
    super.key,
    required this.job,
    this.hasApplied = false,
    this.isProjectView = false,
    this.onReturn,
  });

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> {
  final UserProfileService _userProfileService = UserProfileService();
  Future<UserProfile?>? _clientFuture;

  @override
  void initState() {
    super.initState();
    _clientFuture = _userProfileService.getUserProfile(widget.job.postedBy);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetailsScreen(job: widget.job, hasApplied: widget.hasApplied),
          ),
        );
        if (widget.onReturn != null) {
          widget.onReturn!();
        }
      },
      child: Card(
        margin: const EdgeInsets.all(16.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client Logo and Name at the very top
              FutureBuilder<UserProfile?>(
                future: _clientFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Row(
                      children: [
                        CircleAvatar(radius: 20),
                        SizedBox(width: 12),
                        Text('Loading client...'),
                      ],
                    );
                  }
                  if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
                    return Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          child: Icon(Icons.business),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Unknown Client',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    );
                  }

                  final client = snapshot.data!;
                  return Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: client.profilePictureUrl != null && client.profilePictureUrl!.isNotEmpty
                            ? NetworkImage(client.profilePictureUrl!)
                            : null,
                        child: client.profilePictureUrl == null || client.profilePictureUrl!.isEmpty
                            ? const Icon(Icons.business)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        client.displayName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              // Job Title
              Text(
                widget.job.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              // Job Summary
              Text(
                widget.job.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              // Key Info: Budget, Duration, Experience Level
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.attach_money, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${widget.job.budget} ${widget.job.currency}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            widget.job.timeline,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart_outlined, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'N/A', // Experience Level is not in Job model yet
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Category
              Row(
                children: [
                  const Icon(Icons.category, size: 18),
                  const SizedBox(width: 4),
                  Text(widget.job.category),
                ],
              ),
              const SizedBox(height: 16),
              // Required Skills
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: widget.job.requiredSkills.map((skill) => Chip(label: Text(skill))).toList(),
              ),
              const SizedBox(height: 24),
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.isProjectView)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JobDetailsScreen(job: widget.job, hasApplied: true),
                          ),
                        );
                      },
                      child: const Text('View Project'),
                    )
                  else
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Job "${widget.job.title}" saved for later!')),
                        );
                      },
                      icon: const Icon(Icons.bookmark_border, size: 28),
                      tooltip: 'Save for Later',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}