class WorkExperience {
  final String id;
  final String title;
  final String company;
  final String location;
  final DateTime startDate;
  final DateTime? endDate;
  final String? description;

  WorkExperience({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.startDate,
    this.endDate,
    this.description,
  });

  factory WorkExperience.fromJson(Map<String, dynamic> json) {
    return WorkExperience(
      id: json['id'],
      title: json['title'],
      company: json['company'],
      location: json['location'],
      startDate: DateTime.parse(json['startDate']['_seconds'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['startDate']['_seconds'] * 1000).toIso8601String()
          : json['startDate']), // Handle Firestore timestamp or ISO string
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate']['_seconds'] != null
              ? DateTime.fromMillisecondsSinceEpoch(json['endDate']['_seconds'] * 1000).toIso8601String()
              : json['endDate'])
          : null,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'company': company,
      'location': location,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'description': description,
    };
  }
}
