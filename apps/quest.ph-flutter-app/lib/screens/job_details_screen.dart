import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/screens/edit_job_screen.dart';
import 'package:quest_ph_app/screens/profile_screen.dart';
import 'package:quest_ph_app/services/chat_service.dart';
import 'package:quest_ph_app/screens/chat_screen.dart';
import 'package:quest_ph_app/services/job_service.dart';
import 'package:quest_ph_app/screens/my_applications_screen.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:quest_ph_app/widgets/dispute_section.dart'; // Import DisputeSection

class JobDetailsScreen extends StatefulWidget {
  final Job job;
  final bool hasApplied;
  final bool isProjectView;

  const JobDetailsScreen({
    super.key,
    required this.job,
    this.hasApplied = false,
    this.isProjectView = false,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool isOwner = false;
  bool isFreelancer = false;
  bool _isLoading = false;
  final JobService _jobService = JobService();
  late Job _currentJob;
  late bool _hasApplied;

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
    _hasApplied = widget.hasApplied;
    checkUserRole();
  }

  void checkUserRole() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      if (currentUser.uid == _currentJob.postedBy) {
        setState(() {
          isOwner = true;
        });
      }
      if (currentUser.uid == _currentJob.acceptedFreelancerId) {
        setState(() {
          isFreelancer = true;
        });
      }
    }
  }

  void _fundJob() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final invoiceUrl = await _jobService.fundJob(_currentJob.id);
      final Uri url = Uri.parse(invoiceUrl);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
         throw Exception('Could not launch $invoiceUrl');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _releaseFunds() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await _jobService.releaseFunds(_currentJob.id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Funds released successfully!')));
      await Future.delayed(const Duration(seconds: 1));
      final updatedJob = await _jobService.getJobById(_currentJob.id);
      setState(() => _currentJob = updatedJob);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error releasing funds: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyForJob() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _jobService.applyForJob(_currentJob.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applied for job successfully!')),
      );

      setState(() {
        _currentJob = Job(
          id: _currentJob.id,
          title: _currentJob.title,
          description: _currentJob.description,
          category: _currentJob.category,
          budget: _currentJob.budget,
          currency: _currentJob.currency,
          timeline: _currentJob.timeline,
          requiredSkills: _currentJob.requiredSkills,
          postedBy: _currentJob.postedBy,
          status: _currentJob.status,
          createdAt: _currentJob.createdAt,
          acceptedFreelancerId: _currentJob.acceptedFreelancerId,
          completedByClient: _currentJob.completedByClient,
          completedByFreelancer: _currentJob.completedByFreelancer,
          applicantCount: _currentJob.applicantCount + 1,
          paymentStatus: _currentJob.paymentStatus,
        );
        _hasApplied = true;
      });

      await Future.delayed(const Duration(seconds: 1));
      final updatedJob = await _jobService.getJobById(_currentJob.id);
      setState(() {
        _currentJob = updatedJob;
      });

      Navigator.pop(context);
      Provider.of<UserProvider>(context, listen: false).setSelectedIndex(2);

    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error applying for job: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _acceptApplicant(String applicantId) async {
    try {
      final updatedJob = await _jobService.acceptApplicant(_currentJob.id, applicantId);
      setState(() {
        _currentJob = updatedJob;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applicant accepted!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting applicant: ${e.toString()}')),
      );
    }
  }

  void _cancelApplication() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _jobService.cancelApplication(_currentJob.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application cancelled successfully!')),
      );

      setState(() {
        _currentJob = Job(
          id: _currentJob.id,
          title: _currentJob.title,
          description: _currentJob.description,
          category: _currentJob.category,
          budget: _currentJob.budget,
          currency: _currentJob.currency,
          timeline: _currentJob.timeline,
          requiredSkills: _currentJob.requiredSkills,
          postedBy: _currentJob.postedBy,
          status: _currentJob.status,
          createdAt: _currentJob.createdAt,
          acceptedFreelancerId: _currentJob.acceptedFreelancerId,
          completedByClient: _currentJob.completedByClient,
          completedByFreelancer: _currentJob.completedByFreelancer,
          applicantCount: _currentJob.applicantCount - 1,
          paymentStatus: _currentJob.paymentStatus,
        );
        _hasApplied = false;
      });

      await Future.delayed(const Duration(seconds: 1));
      final updatedJob = await _jobService.getJobById(_currentJob.id);
      setState(() {
        _currentJob = updatedJob;
      });

      Navigator.pop(context);
      Provider.of<UserProvider>(context, listen: false).setSelectedIndex(2);

    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cancelling application: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToEditScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditJobScreen(job: _currentJob),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _navigateToEditScreen,
              tooltip: 'Edit Job',
            ),
        ],
      ),
      body: StreamBuilder<Job>(
        stream: _jobService.getJobStream(widget.job.id),
        initialData: widget.job,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final job = snapshot.data ?? widget.job;
          // Update local state if needed for other logic, but usually UI should rely on 'job'
          // We keep _currentJob synced for the methods that use it, though best to refactor them.
          if (snapshot.hasData) {
             _currentJob = job;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: ClientJobDetailsView(
              job: job,
              isOwner: isOwner,
              isFreelancer: isFreelancer,
              onAcceptApplicant: _acceptApplicant,
              onFundJob: _fundJob,
              onReleaseFunds: _releaseFunds,
            ),
          );
        },
      ),
      floatingActionButton: !isOwner && !widget.isProjectView
          ? FloatingActionButton.extended(
              onPressed: _hasApplied ? _cancelApplication : _applyForJob,
              label: _isLoading
                  ? const SizedBox.shrink()
                  : Text(_hasApplied ? 'Cancel Application' : 'Apply Now'),
              icon: _isLoading
                  ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white))
                  : Icon(_hasApplied ? Icons.cancel : Icons.send),
            )
          : null,
    );
  }
}

class ClientJobDetailsView extends StatelessWidget {
  final Job job;
  final bool isOwner; // New field
  final bool isFreelancer;
  final JobService _jobService = JobService();
  final ChatService _chatService = ChatService();
  final UserProfileService _userProfileService = UserProfileService();
  final void Function(String) onAcceptApplicant;
  final VoidCallback? onFundJob;
  final VoidCallback? onReleaseFunds;

  ClientJobDetailsView({
    super.key,
    required this.job,
    required this.isOwner,
    required this.isFreelancer,
    required this.onAcceptApplicant,
    this.onFundJob,
    this.onReleaseFunds,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numberFormat = NumberFormat.currency(
      symbol: job.currency.isNotEmpty ? job.currency : '\$',
      decimalDigits: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (job.paymentStatus == 'funded' || job.disputeStatus != 'none')
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: DisputeSection(
              job: job,
              isClient: isOwner,
              isFreelancer: isFreelancer,
            ),
          ),
        Text(
          job.title,
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoColumn(context, Icons.attach_money, 'Budget', numberFormat.format(job.budget)),
                _buildInfoColumn(context, Icons.category, 'Category', job.category),
                _buildInfoColumn(context, Icons.timer_outlined, 'Timeline', job.timeline),
                _buildInfoColumn(context, Icons.work_history_outlined, 'Status', job.status,
                    statusColor: job.status == 'open' ? Colors.green : Colors.orange),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (isOwner && job.paymentStatus == 'unfunded') ...[
            SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                    onPressed: onFundJob,
                    icon: const Icon(Icons.payment),
                    label: const Text('Fund Job'),
                ),
            ),
            const SizedBox(height: 24),
        ],
        if (isOwner && job.paymentStatus == 'pending_payment') ...[
             Container(
                 width: double.infinity,
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
                 child: Column(
                   children: [
                     Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: const [
                             Icon(Icons.hourglass_top, color: Colors.deepOrange),
                             SizedBox(width: 8),
                             Text('Payment Pending', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                         ],
                     ),
                     if (job.invoiceUrl != null) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () async {
                             final Uri url = Uri.parse(job.invoiceUrl!);
                             if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                                debugPrint('Could not launch ${job.invoiceUrl}');
                             }
                          }, 
                          child: const Text("Complete Payment")
                        )
                     ]
                   ]
                 ),
             ),
             const SizedBox(height: 24),
        ],
        if (job.paymentStatus == 'funded') ...[
             Container(
                 width: double.infinity,
                 padding: const EdgeInsets.all(16),
                 decoration: BoxDecoration(
                    color: Colors.green.shade50, 
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200)
                 ),
                 child: Row(
                     children: [
                         const Icon(Icons.verified_user, color: Colors.green, size: 32),
                         const SizedBox(width: 16),
                         Expanded(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: const [
                               Text('Job Funded', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                               Text('Payment is secured in escrow.', style: TextStyle(color: Colors.green, fontSize: 12)),
                             ],
                           ),
                         ),
                     ],
                 ),
             ),
             const SizedBox(height: 16),
             if (isOwner && job.acceptedFreelancerId != null)
                 SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                        onPressed: onReleaseFunds,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Approve & Release Funds'),
                        style: FilledButton.styleFrom(backgroundColor: Colors.green),
                    ),
                 ),
             const SizedBox(height: 24),
        ],
        if (job.paymentStatus == 'released' || job.paymentStatus == 'paid_out') ...[
             Container(
                 width: double.infinity,
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(8)),
                 child: Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: const [
                         Icon(Icons.handshake, color: Colors.blue),
                         SizedBox(width: 8),
                         Text('Funds Released', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                     ],
                 ),
             ),
             const SizedBox(height: 24),
        ],
        Text('Job Description', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(job.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 24),
        Text('Required Skills', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: job.requiredSkills.map((skill) => Chip(label: Text(skill))).toList(),
        ),
        const SizedBox(height: 24),
        if (!isOwner) ...[
          Text('About the Client', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildClientProfile(context),
          const SizedBox(height: 24),
        ],
        Text('Applicants', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        // Conditionally display applicants list or count
        if (isOwner)
          _buildApplicantsList(context)
        else
          Text(
            '${job.applicantCount} applicants',
            style: theme.textTheme.titleMedium,
          ),
      ],
    );
  }

  Widget _buildInfoColumn(BuildContext context, IconData icon, String label, String value, {Color? statusColor}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 28),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: statusColor,
          ),
        ),
      ],
    );
  }

  Widget _buildApplicantsList(BuildContext context) {
    return FutureBuilder<List<UserProfile>>(
      future: _jobService.getApplicantsForJob(job.id),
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
              child: Text('No applicants yet.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
          );
        }

        final applicants = snapshot.data!;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: applicants.length,
          itemBuilder: (context, index) {
            final applicant = applicants[index];
            final isAccepted = job.acceptedFreelancerId == applicant.uid;
            return Card(
              margin: const EdgeInsets.only(bottom: 12.0),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: applicant.profilePictureUrl != null && applicant.profilePictureUrl!.isNotEmpty
                          ? NetworkImage(applicant.profilePictureUrl!)
                          : null,
                      child: applicant.profilePictureUrl == null || applicant.profilePictureUrl!.isEmpty
                          ? const Icon(Icons.person, size: 30)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(applicant.displayName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(applicant.tagline, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.person_search),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfileScreen(userId: applicant.uid),
                              ),
                            );
                          },
                          tooltip: 'View Profile',
                        ),
                        IconButton(
                          icon: const Icon(Icons.message),
                          onPressed: () async {
                            try {
                              final chatId = await _chatService.createChat(applicant.uid);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    chatId: chatId,
                                    otherUserId: applicant.uid,
                                  ),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error creating chat: $e')),
                              );
                            }
                          },
                          tooltip: 'Message',
                        ),
                        if (isOwner)
                          isAccepted
                              ? const Chip(label: Text('Accepted'), backgroundColor: Colors.green)
                              : ElevatedButton(
                                  onPressed: () => onAcceptApplicant(applicant.uid),
                                  child: const Text('Accept'),
                                ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildClientProfile(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _userProfileService.getUserProfile(job.postedBy),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32.0),
              child: Text('Client information not available.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
          );
        }

        final client = snapshot.data!;

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: client.profilePictureUrl != null && client.profilePictureUrl!.isNotEmpty
                      ? NetworkImage(client.profilePictureUrl!)
                      : null,
                  child: client.profilePictureUrl == null || client.profilePictureUrl!.isEmpty
                      ? const Icon(Icons.person, size: 30)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(client.displayName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(client.tagline ?? '', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.person_search),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(userId: client.uid),
                          ),
                        );
                      },
                      tooltip: 'View Profile',
                    ),
                    IconButton(
                      icon: const Icon(Icons.message),
                      onPressed: () async {
                        try {
                          final chatId = await _chatService.createChat(client.uid);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                chatId: chatId,
                                otherUserId: client.uid,
                              ),
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error creating chat: $e')),
                          );
                        }
                      },
                      tooltip: 'Message',
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
