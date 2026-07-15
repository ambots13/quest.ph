import 'package:cloud_firestore/cloud_firestore.dart';

enum DisputeStatus {
  none,
  triggered,
  negotiating,
  arbitration,
  resolved,
}

class Dispute {
  final String id;
  final String jobId;
  final String clientId;
  final String freelancerId;
  final DisputeStatus status;
  final String triggeredBy;
  final DateTime triggeredAt;
  final DateTime negotiationExpiry;
  final List<Offer> offers;
  final Resolution? resolution;
  final String? adminNotes;
  final bool fundsLocked;
  final double adminFeePercentage;

  Dispute({
    required this.id,
    required this.jobId,
    required this.clientId,
    required this.freelancerId,
    required this.status,
    required this.triggeredBy,
    required this.triggeredAt,
    required this.negotiationExpiry,
    required this.offers,
    this.resolution,
    this.adminNotes,
    this.fundsLocked = false,
    this.adminFeePercentage = 0.4,
  });

  factory Dispute.fromJson(Map<String, dynamic> json) {
    return Dispute(
      id: json['id'] ?? '',
      jobId: json['jobId'] ?? '',
      clientId: json['clientId'] ?? '',
      freelancerId: json['freelancerId'] ?? '',
      status: DisputeStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => DisputeStatus.none,
      ),
      triggeredBy: json['triggeredBy'] ?? '',
      triggeredAt: DateTime.parse(json['triggeredAt']),
      negotiationExpiry: DateTime.parse(json['negotiationExpiry']),
      offers: (json['offers'] as List<dynamic>?)
              ?.map((e) => Offer.fromJson(e))
              .toList() ??
          [],
      resolution: json['resolution'] != null
          ? Resolution.fromJson(json['resolution'])
          : null,
      adminNotes: json['adminNotes'],
      fundsLocked: json['fundsLocked'] ?? false,
      adminFeePercentage: (json['adminFeePercentage'] as num?)?.toDouble() ?? 0.4,
    );
  }

  factory Dispute.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Dispute(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      clientId: data['clientId'] ?? '',
      freelancerId: data['freelancerId'] ?? '',
      status: DisputeStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => DisputeStatus.none,
      ),
      triggeredBy: data['triggeredBy'] ?? '',
      triggeredAt: (data['triggeredAt'] as Timestamp).toDate(),
      negotiationExpiry: (data['negotiationExpiry'] as Timestamp).toDate(),
      offers: (data['offers'] as List<dynamic>?)
              ?.map((e) => Offer.fromJson(e))
              .toList() ??
          [],
      resolution: data['resolution'] != null
          ? Resolution.fromJson(data['resolution'])
          : null,
      adminNotes: data['adminNotes'],
      fundsLocked: data['fundsLocked'] ?? false,
      adminFeePercentage: (data['adminFeePercentage'] as num?)?.toDouble() ?? 0.4,
    );
  }
}

class Offer {
  final double amount;
  final String madeBy;
  final DateTime timestamp;

  Offer({
    required this.amount,
    required this.madeBy,
    required this.timestamp,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      amount: (json['amount'] as num).toDouble(),
      madeBy: json['madeBy'] ?? '',
      timestamp: json['timestamp'] is String 
          ? DateTime.parse(json['timestamp']) 
          : (json['timestamp'] as Timestamp).toDate(),
    );
  }
}

class Resolution {
  final String type;
  final Map<String, dynamic> outcome;

  Resolution({
    required this.type,
    required this.outcome,
  });

  factory Resolution.fromJson(Map<String, dynamic> json) {
    return Resolution(
      type: json['type'] ?? '',
      outcome: json['outcome'] ?? {},
    );
  }
}
