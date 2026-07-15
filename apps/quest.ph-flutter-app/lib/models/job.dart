
import 'package:cloud_firestore/cloud_firestore.dart';

class Job {
  final String id;
  final String title;
  final String description;
  final String category;
  final double budget;
  final String currency;
  final String timeline;
  final List<String> requiredSkills;
  final String postedBy;
  final String status; // e.g., 'open', 'closed', 'pending'
  final String? acceptedFreelancerId; // New field
  final bool completedByClient; // New field
  final bool completedByFreelancer; // New field
  final DateTime? createdAt;
  final int applicantCount;
  final String paymentStatus; // 'unfunded', 'pending_payment', 'funded', 'released', 'paid_out'
  final String? invoiceUrl;
  final String disputeStatus; // 'none', 'triggered', 'negotiating', 'arbitration', 'resolved'
  final String? disputeTriggeredBy;
  final DateTime? disputeTriggeredAt;
  final DateTime? negotiationExpiry;
  final bool fundsLocked;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.currency,
    required this.timeline,
    required this.requiredSkills,
    required this.postedBy,
    required this.status,
    this.acceptedFreelancerId, // Made optional
    this.completedByClient = false, // Initialize with a default value
    this.completedByFreelancer = false, // Initialize with a default value
    this.createdAt,
    this.applicantCount = 0,
    this.paymentStatus = 'unfunded',
    this.invoiceUrl,
    this.disputeStatus = 'none',
    this.disputeTriggeredBy,
    this.disputeTriggeredAt,
    this.negotiationExpiry,
    this.fundsLocked = false,
  });

  factory Job.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Job(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      budget: (data['budget'] as num?)?.toDouble() ?? 0.0,
      currency: data['currency'] ?? '',
      timeline: data['timeline'] ?? '',
      requiredSkills: List<String>.from(data['requiredSkills'] ?? []),
      postedBy: data['postedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      status: data['status'] ?? 'open',
      acceptedFreelancerId: data['acceptedFreelancerId'],
      completedByClient: data['completedByClient'] ?? false,
      completedByFreelancer: data['completedByFreelancer'] ?? false,
      applicantCount: (data['applicantCount'] as num?)?.toInt() ?? 0,
      paymentStatus: data['paymentStatus'] ?? 'unfunded',
      invoiceUrl: data['invoiceUrl'],
      disputeStatus: data['disputeStatus'] ?? 'none',
      disputeTriggeredBy: data['disputeTriggeredBy'],
      disputeTriggeredAt: (data['disputeTriggeredAt'] as Timestamp?)?.toDate(),
      negotiationExpiry: (data['negotiationExpiry'] as Timestamp?)?.toDate(),
      fundsLocked: data['fundsLocked'] ?? false,
    );
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    String? acceptedFreelancerId = json['acceptedFreelancerId']?.toString();
    if (acceptedFreelancerId == 'null') acceptedFreelancerId = null;
    
    // Helper to safely get string
    String safeString(dynamic value) => value?.toString() ?? '';

    return Job(
      id: safeString(json['id']),
      title: safeString(json['title']),
      description: safeString(json['description']),
      category: safeString(json['category']),
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      currency: safeString(json['currency']),
      timeline: safeString(json['timeline']),
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
      postedBy: safeString(json['postedBy']),
      createdAt: json['createdAt'] is Timestamp 
          ? (json['createdAt'] as Timestamp).toDate() 
          : (json['createdAt'] is String ? DateTime.tryParse(json['createdAt']) : null),
      status: safeString(json['status']).isEmpty ? 'open' : safeString(json['status']),
      acceptedFreelancerId: acceptedFreelancerId,
      completedByClient: json['completedByClient'] ?? false,
      completedByFreelancer: json['completedByFreelancer'] ?? false,
      applicantCount: (json['applicantCount'] as num?)?.toInt() ?? 0,
      paymentStatus: safeString(json['paymentStatus']).isEmpty ? 'unfunded' : safeString(json['paymentStatus']),
      invoiceUrl: json['invoiceUrl']?.toString(),
      disputeStatus: safeString(json['disputeStatus']).isEmpty ? 'none' : safeString(json['disputeStatus']),
      disputeTriggeredBy: json['disputeTriggeredBy']?.toString(),
      disputeTriggeredAt: json['disputeTriggeredAt'] != null ? DateTime.tryParse(json['disputeTriggeredAt'].toString()) : null,
      negotiationExpiry: json['negotiationExpiry'] != null ? DateTime.tryParse(json['negotiationExpiry'].toString()) : null,
      fundsLocked: json['fundsLocked'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {
      'title': title,
      'description': description,
      'category': category,
      'budget': budget,
      'currency': currency,
      'timeline': timeline,
      'requiredSkills': requiredSkills,
      'postedBy': postedBy,
      'status': status,
      'acceptedFreelancerId': acceptedFreelancerId,
      'completedByClient': completedByClient,
      'completedByFreelancer': completedByFreelancer,
      'applicantCount': applicantCount,
      'paymentStatus': paymentStatus,
      'invoiceUrl': invoiceUrl,
    };
    if (createdAt != null) {
      data['createdAt'] = Timestamp.fromDate(createdAt!);
    }
    return data;
  }

  Map<String, dynamic> toCreateDto() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'budget': budget,
      'currency': currency,
      'timeline': timeline,
      'requiredSkills': requiredSkills,
      'acceptedFreelancerId': acceptedFreelancerId,
      'completedByClient': completedByClient,
      'completedByFreelancer': completedByFreelancer,
      // paymentStatus is usually set by backend defaults or explicit logic, but we can include it if needed.
      // Usually better to let backend set default 'unfunded'.
    };
  }

  Map<String, dynamic> toUpdateDto() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'budget': budget,
      'currency': currency,
      'timeline': timeline,
      'requiredSkills': requiredSkills,
      'status': status,
      'acceptedFreelancerId': acceptedFreelancerId,
      'completedByClient': completedByClient,
      'completedByFreelancer': completedByFreelancer,
      // Don't allow updating paymentStatus directly via this DTO usually, 
      // but for MVP consistency with other fields...
    };
  }
}
