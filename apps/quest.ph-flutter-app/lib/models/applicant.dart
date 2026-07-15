import 'package:cloud_firestore/cloud_firestore.dart';

class Applicant {
  final String uid;
  final String name;
  final String tagline;
  final String avatarUrl;
  final DateTime appliedAt;

  Applicant({
    required this.uid,
    required this.name,
    required this.tagline,
    required this.avatarUrl,
    required this.appliedAt,
  });

  factory Applicant.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Applicant(
      uid: doc.id, // Assuming the document ID is the user's UID
      name: data['name'] ?? '',
      tagline: data['tagline'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
