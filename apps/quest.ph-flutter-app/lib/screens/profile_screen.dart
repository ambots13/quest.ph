import 'package:quest_ph_app/screens/my_projects_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/screens/chat_screen.dart';
import 'package:quest_ph_app/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/models/work_experience.dart';
import 'package:quest_ph_app/models/portfolio_item.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:intl/intl.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/screens/edit_profile_screen.dart';
import 'package:quest_ph_app/screens/add_edit_experience_screen.dart';
import 'package:quest_ph_app/screens/add_edit_portfolio_screen.dart';
import 'package:quest_ph_app/screens/add_edit_education_screen.dart'; // Import AddEditEducationScreen
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/services/job_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:quest_ph_app/screens/payment_settings_screen.dart'; // Import PaymentSettingsScreen
import 'package:quest_ph_app/screens/admin_dashboard_screen.dart'; // Import AdminDashboardScreen

class ProfileScreen extends StatefulWidget {
  final String? userId;
  final String? jobId;

  const ProfileScreen({super.key, this.userId, this.jobId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserProfileService _userProfileService = UserProfileService();
  final JobService _jobService = JobService();
  final ChatService _chatService = ChatService();
  late Future<UserProfile?> _userProfileFuture;
  Future<Job?>? _jobFuture;
  Future<List<WorkExperience>>? _experiencesFuture;
  Future<List<PortfolioItem>>? _portfolioFuture;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final profileId = widget.userId ?? _currentUserId;

    if (profileId == null) {
      _userProfileFuture = Future.value(null);
      _experiencesFuture = Future.value([]);
      _portfolioFuture = Future.value([]);
    } else {
      _userProfileFuture = _userProfileService.getUserProfile(profileId);
      _experiencesFuture = _userProfileService.getExperiences(userId: profileId);
      _portfolioFuture = _userProfileService.getPortfolioItems(userId: profileId);
    }

    if (widget.jobId != null) {
      _jobFuture = _jobService.getJobById(widget.jobId!);
    }
  }

  void _refreshExperiences() {
    final profileId = widget.userId ?? _currentUserId;
    if (profileId != null) {
      setState(() {
        _experiencesFuture = _userProfileService.getExperiences(userId: profileId);
      });
    }
  }

  void _refreshPortfolio() {
    final profileId = widget.userId ?? _currentUserId;
    if (profileId != null) {
      setState(() {
        _portfolioFuture = _userProfileService.getPortfolioItems(userId: profileId);
      });
    }
  }

  void _refreshProfile() {
    final profileId = widget.userId ?? _currentUserId;
    if (profileId != null) {
      setState(() {
        _userProfileFuture = _userProfileService.getUserProfile(profileId);
      });
    }
  }

  Future<void> _launchURL(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('External Link Warning'),
          content: Text('You are about to leave quest.ph to visit:\n\n$urlString\n\nEnsure you trust this site before proceeding.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Visit Site'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      if (!await launchUrl(url)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not launch $urlString')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isOwnProfile = widget.userId == null || widget.userId == _currentUserId;

    return Scaffold(
      body: FutureBuilder<UserProfile?>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Profile not found or an error occurred.'),
            );
          }

          final userProfile = snapshot.data!;

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(context, userProfile, isOwnProfile),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userProfile.tagline,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w300),
                      ),
                      const SizedBox(height: 16),
                      if (!isOwnProfile)
                        FutureBuilder<Job?>(
                          future: _jobFuture,
                          builder: (context, jobSnapshot) {
                            if (jobSnapshot.connectionState == ConnectionState.waiting) {
                              return const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()));
                            }
                            return _buildActionButtons(context, userProfile.uid, jobSnapshot.data);
                          },
                        ),
                      const SizedBox(height: 24),
                      _buildKeyInfoCard(context, userProfile),
                      if (isOwnProfile) ...[
                        const SizedBox(height: 16),
                        _buildPaymentSettingsCard(context),
                      ],
                      if (isOwnProfile && userProfile.userRole == UserRole.freelancer) ...[
                        const SizedBox(height: 16),
                        _buildMyProjectsCard(context),
                      ],
                      const SizedBox(height: 24),
                      _buildAboutCard(context, userProfile),
                      const SizedBox(height: 16),
                      _buildSkillsCard(context, userProfile),
                      const SizedBox(height: 16),
                      _buildPortfolioCard(context, isOwnProfile),
                      const SizedBox(height: 16),
                      _buildExperienceCard(context, isOwnProfile),
                      const SizedBox(height: 16),
                      _buildEducationCard(context, userProfile, isOwnProfile),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentSettingsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.account_balance_wallet_outlined),
        title: const Text('Payment Methods'),
        subtitle: const Text('Manage bank account for payouts'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PaymentSettingsScreen()),
          );
        },
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(BuildContext context, UserProfile userProfile, bool isOwnProfile) {
    return SliverAppBar(
      expandedHeight: 250.0,
      pinned: true,
      elevation: 1,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
        centerTitle: true,
        title: Text(
          userProfile.displayName,
          style: const TextStyle(shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(1, 1))]),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              userProfile.profilePictureUrl?.isNotEmpty == true
                  ? userProfile.profilePictureUrl!
                  : 'https://picsum.photos/seed/placeholder/800/600',
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.0, 0.8),
                  end: Alignment(0.0, 0.0),
                  colors: <Color>[
                    Color(0x80000000),
                    Color(0x00000000),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (isOwnProfile && userProfile.isAdmin)
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
              );
            },
            tooltip: 'Admin Dashboard',
          ),
        if (isOwnProfile)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditProfileScreen()),
              );
            },
            tooltip: 'Edit Profile',
          ),
      ],
    );
  }

  Widget _buildKeyInfoCard(BuildContext context, UserProfile userProfile) {
    final numberFormat = NumberFormat.currency(
      symbol: userProfile.currency.isNotEmpty ? userProfile.currency : '\$',
      decimalDigits: 0,
    );

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            if (userProfile.userRole == UserRole.freelancer) ...[
              _buildInfoColumn(context, Icons.attach_money, 'Rate', '${numberFormat.format(userProfile.hourlyRate)}/hr'),
              _buildInfoColumn(context, Icons.access_time, 'Availability', userProfile.availability),
              _buildInfoColumn(context, Icons.check_circle_outline, 'Projects', userProfile.numberOfProjects.toString()),
            ] else ...[
              _buildInfoColumn(context, Icons.business_center_outlined, 'Hiring', 'Actively Hiring'),
              _buildInfoColumn(context, Icons.assignment_turned_in_outlined, 'Jobs Posted', userProfile.jobsPosted.toString()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 28),
        const SizedBox(height: 8),
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, String otherUserId, [Job? job]) {
    final isFreelancerAccepted = job != null && job.acceptedFreelancerId == otherUserId;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.send_outlined),
          label: const Text('Message'),
          onPressed: () async {
            try {
              final chatId = await _chatService.createChat(otherUserId);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    chatId: chatId,
                    otherUserId: otherUserId,
                  ),
                ),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error creating chat: $e')),
              );
            }
          },
        ),
        const SizedBox(width: 8),
        if (!isFreelancerAccepted)
          FilledButton.tonalIcon(
            icon: const Icon(Icons.playlist_add_check),
            label: const Text('Invite to Job'),
            onPressed: () { /* TODO */ },
          ),
      ],
    );
  }

  Widget _buildMyProjectsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.work_history),
        title: const Text('My Projects'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyProjectsScreen()),
          );
        },
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context, UserProfile userProfile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('About Me', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(userProfile.aboutMe, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsCard(BuildContext context, UserProfile userProfile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Skills', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: userProfile.skills.map((skill) => Chip(
                label: Text(skill),
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceCard(BuildContext context, bool isOwnProfile) {
    return FutureBuilder<List<WorkExperience>>(
      future: _experiencesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())));
        }
        if (snapshot.hasError) {
          return Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Error: ${snapshot.error}')));
        }
        final experiences = snapshot.data ?? [];

        if (experiences.isEmpty && !isOwnProfile) {
          return const SizedBox.shrink();
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Work Experience', style: Theme.of(context).textTheme.titleLarge),
                    if (isOwnProfile)
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AddEditExperienceScreen()),
                          );
                          if (result == true) {
                            _refreshExperiences();
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (experiences.isEmpty && isOwnProfile)
                  _buildEmptyState(
                    context, 
                    'No work experience added yet.', 
                    Icons.work_off_outlined
                  )
                else
                  ...experiences.map((experience) => Column(
                    children: [
                      _buildExperienceItem(context, experience, isOwnProfile),
                      if (experiences.last != experience) const Divider(height: 24),
                    ],
                  )).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceItem(BuildContext context, WorkExperience experience, bool isOwnProfile) {
    final dates = '${DateFormat.yMMMd().format(experience.startDate)} - ${experience.endDate != null ? DateFormat.yMMMd().format(experience.endDate!) : 'Present'}';
    
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.work_outline, size: 24),
      ),
      title: Text(experience.title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('${experience.company} • $dates', style: Theme.of(context).textTheme.bodyMedium),
          if (experience.description != null && experience.description!.isNotEmpty) ...[
             const SizedBox(height: 8),
             Text(experience.description!),
          ]
        ],
      ),
      trailing: isOwnProfile
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AddEditExperienceScreen(experience: experience)),
                    );
                    if (result == true) {
                      _refreshExperiences();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Experience'),
                        content: const Text('Are you sure you want to delete this experience?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      try {
                        await _userProfileService.deleteExperience(experience.id);
                        _refreshExperiences();
                      } catch (e) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text('Error deleting experience: $e')),
                         );
                      }
                    }
                  },
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildEducationCard(BuildContext context, UserProfile userProfile, bool isOwnProfile) {
    if (userProfile.educationHistory.isEmpty && !isOwnProfile) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Education', style: Theme.of(context).textTheme.titleLarge),
                if (isOwnProfile)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddEditEducationScreen()),
                      );
                      if (result == true) {
                        _refreshProfile();
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (userProfile.educationHistory.isEmpty)
              _buildEmptyState(context, 'No education history added.', Icons.school_outlined)
            else
              ...userProfile.educationHistory.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school_outlined, size: 24),
                      ),
                      title: Text(item['degree']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text('${item['institution']!} • ${item['dates']!}'),
                      ),
                      trailing: isOwnProfile
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddEditEducationScreen(
                                          educationItem: item,
                                          index: index,
                                        ),
                                      ),
                                    );
                                    if (result == true) {
                                      _refreshProfile();
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 20),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete Education'),
                                        content: const Text('Are you sure you want to delete this entry?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      try {
                                        await _userProfileService.deleteEducation(userProfile.uid, index);
                                        _refreshProfile();
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Error deleting education: $e')),
                                          );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ],
                            )
                          : null,
                    ),
                    if (index != userProfile.educationHistory.length - 1) const Divider(height: 24),
                  ],
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioCard(BuildContext context, bool isOwnProfile) {
    return FutureBuilder<List<PortfolioItem>>(
      future: _portfolioFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())));
        }
        if (snapshot.hasError) {
          return Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Error: ${snapshot.error}')));
        }
        final items = snapshot.data ?? [];

        if (items.isEmpty && !isOwnProfile) {
          return const SizedBox.shrink();
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Portfolio', style: Theme.of(context).textTheme.titleLarge),
                    if (isOwnProfile)
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AddEditPortfolioScreen()),
                          );
                          if (result == true) {
                            _refreshPortfolio();
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (items.isEmpty && isOwnProfile)
                  _buildEmptyState(context, 'Showcase your work here.', Icons.collections_outlined)
                else
                  SizedBox(
                    height: 240, 
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        return _buildPortfolioItem(context, items[index], isOwnProfile);
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPortfolioItem(BuildContext context, PortfolioItem item, bool isOwnProfile) {
    return InkWell(
      onTap: item.link != null ? () => _launchURL(context, item.link!) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: item.imageUrl != null
                  ? Image.network(item.imageUrl!, fit: BoxFit.cover, width: double.infinity)
                  : Container(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      child: Center(
                        child: Icon(Icons.image_outlined, size: 48, color: Theme.of(context).colorScheme.outline),
                      ),
                    ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.link != null)
                           Padding(
                            padding: const EdgeInsets.only(left: 4.0),
                            child: Icon(Icons.open_in_new, size: 16, color: Theme.of(context).colorScheme.primary),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (item.description != null)
                      Text(
                        item.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const Spacer(),
                    if (isOwnProfile)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => AddEditPortfolioScreen(portfolioItem: item)),
                              );
                              if (result == true) {
                                _refreshPortfolio();
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.edit, size: 18, color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Project'),
                                  content: const Text('Are you sure you want to delete this project?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                try {
                                  await _userProfileService.deletePortfolioItem(item.id);
                                  _refreshPortfolio();
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error deleting project: $e')),
                                    );
                                  }
                                }
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.delete, size: 18, color: Theme.of(context).colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
