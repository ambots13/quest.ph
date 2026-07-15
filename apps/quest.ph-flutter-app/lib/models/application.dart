import 'package:cloud_firestore/cloud_firestore.dart';

class JobApplication {
  final String id;
  final String jobId;
  final String applicantId;
  final Timestamp appliedAt;
  final String status;

  JobApplication({
    required this.id,
    required this.jobId,
    required this.applicantId,
    required this.appliedAt,
    this.status = 'submitted',
  });

  factory JobApplication.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return JobApplication(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      applicantId: data['applicantId'] ?? '',
      appliedAt: data['appliedAt'] ?? Timestamp.now(),
      status: data['status'] ?? 'submitted',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'jobId': jobId,
      'applicantId': applicantId,
      'appliedAt': FieldValue.serverTimestamp(),
      'status': status,
    };
  }
}
