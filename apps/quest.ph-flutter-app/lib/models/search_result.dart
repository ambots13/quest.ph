import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/models/user_profile.dart';

enum SearchResultType {
  job,
  freelancer,
}

class SearchResult {
  final SearchResultType type;
  final Job? job;
  final UserProfile? freelancer;

  SearchResult({
    required this.type,
    this.job,
    this.freelancer,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    final typeString = json['type'] as String;
    if (typeString == 'job') {
      return SearchResult(
        type: SearchResultType.job,
        job: Job.fromJson(json['data'] as Map<String, dynamic>),
      );
    } else if (typeString == 'freelancer') {
      return SearchResult(
        type: SearchResultType.freelancer,
        freelancer: UserProfile.fromJson(json['data'] as Map<String, dynamic>),
      );
    } else {
      throw ArgumentError('Unknown SearchResultType: $typeString');
    }
  }
}
