import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:quest_ph_app/models/search_result.dart';

class SearchService {
  final String _searchUrl = const String.fromEnvironment('BASE_URL', defaultValue: 'http://127.0.0.1:3000') + '/search';
  final String _filtersUrl = const String.fromEnvironment('BASE_URL', defaultValue: 'http://127.0.0.1:3000') + '/filters';

  Future<Map<String, List<String>>> getFilters() async {
    try {
      final response = await http.get(Uri.parse(_filtersUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<String> jobCategories = List<String>.from(data['jobCategories'] ?? []);
        final List<String> freelancerSkills = List<String>.from(data['freelancerSkills'] ?? []);
        return {
          'jobCategories': jobCategories,
          'freelancerSkills': freelancerSkills,
        };
      } else {
        print('Failed to load filters: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('Error fetching filters: $e');
      return {};
    }
  }

  Future<List<SearchResult>> search(String query, String? category, List<String> filters) async {
    if (query.isEmpty && category == null && filters.isEmpty) {
      return [];
    }

    try {
      String url = '$_searchUrl?q=$query';
      if (category != null) {
        url += '&category=$category';
      }
      if (filters.isNotEmpty) {
        url += '&filters=${filters.join(',')}';
      }
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> jobData = data['jobs'] ?? [];
        final List<dynamic> freelancerData = data['freelancers'] ?? [];

        final List<SearchResult> results = [];

        for (var item in jobData) {
          results.add(SearchResult.fromJson({'type': 'job', 'data': item}));
        }
        for (var item in freelancerData) {
          results.add(SearchResult.fromJson({'type': 'freelancer', 'data': item}));
        }
        return results;
      } else {
        // Handle error response
        print('Failed to load search results: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      // Handle network or parsing errors
      print('Error during search: $e');
      return [];
    }
  }
}
