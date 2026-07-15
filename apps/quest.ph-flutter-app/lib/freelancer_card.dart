import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/screens/profile_screen.dart';

class FreelancerCard extends StatelessWidget {
  final UserProfile freelancer;

  const FreelancerCard({super.key, required this.freelancer});

  @override
  Widget build(BuildContext context) {
    final bool hasProfilePicture = freelancer.profilePictureUrl != null && freelancer.profilePictureUrl!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: hasProfilePicture
              ? NetworkImage(freelancer.profilePictureUrl!)
              : null,
          child: !hasProfilePicture
              ? const Icon(Icons.person)
              : null,
        ),
        title: Text(freelancer.displayName),
        subtitle: Text(freelancer.tagline),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfileScreen(userId: freelancer.uid),
            ),
          );
        },
      ),
    );
  }
}
