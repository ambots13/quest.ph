
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/freelancer_card.dart';
import 'package:quest_ph_app/job_card.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/services/search_service.dart';
import 'package:quest_ph_app/models/search_result.dart';
import 'package:quest_ph_app/screens/job_details_screen.dart';
import 'package:quest_ph_app/screens/profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SearchService _searchService = SearchService();
  List<SearchResult> _searchResults = [];
  bool _isLoading = false;
  String _selectedCategory = 'Jobs';
  List<String> _selectedFilters = [];
  Timer? _debounce;
  List<String> _jobCategories = [];
  List<String> _freelancerSkills = [];
  bool _isFetchingFilters = false;

  @override
  void initState() {
    super.initState();
    final userRole = Provider.of<UserProvider>(context, listen: false).userRole;
    if (userRole == UserRole.client) {
      _selectedCategory = 'Freelancers';
    } else {
      _selectedCategory = 'Jobs';
    }
    _fetchFilters();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchFilters() async {
    setState(() {
      _isFetchingFilters = true;
    });
    try {
      final filters = await _searchService.getFilters();
      if (!mounted) return; // Add this check
      setState(() {
        _jobCategories = filters['jobCategories'] ?? [];
        _freelancerSkills = filters['freelancerSkills'] ?? [];
      });
    } catch (e) {
      print('Error fetching filters: $e');
    } finally {
      if (!mounted) return; // Add this check
      setState(() {
        _isFetchingFilters = false;
      });
    }
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text, _selectedCategory, _selectedFilters);
    });
  }

  Future<void> _performSearch(
      String query, String? category, List<String> filters) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final results = await _searchService.search(query, category, filters);
      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      print('Error performing search: $e');
      // Optionally show an error message to the user
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showFilterSheet() {
    if (_selectedCategory == null) {
      setState(() {
        _selectedCategory = 'Jobs';
      });
    }
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: _isFetchingFilters
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filter by:',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8.0,
                          children: (_selectedCategory == 'Jobs'
                                  ? _jobCategories
                                  : _freelancerSkills)
                              .map((filter) {
                            final isSelected = _selectedFilters.contains(filter);
                            return FilterChip(
                              label: Text(filter),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedFilters.add(filter);
                                  } else {
                                    _selectedFilters.remove(filter);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                _performSearch(
                                    _searchController.text,
                                    _selectedCategory,
                                    _selectedFilters);
                                Navigator.pop(context);
                              },
                              child: const Text('Apply'),
                            ),
                          ],
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search for jobs or freelancers...',
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        items: ['Jobs', 'Freelancers']
                            .map((String value) => DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                ))
                            .toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategory = newValue!;
                            _selectedFilters.clear(); // Clear filters
                            _performSearch(
                                _searchController.text, _selectedCategory, _selectedFilters);
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _showFilterSheet,
                      icon: const Icon(Icons.filter_list),
                      label: const Text('Filters'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _selectedCategory = 'Jobs';
                          _selectedFilters.clear();
                          _performSearch('', null, []);
                        });
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _searchResults.isEmpty && _searchController.text.isNotEmpty
              ? const Center(
                  child: Text('No results found'),
                )
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final result = _searchResults[index];
                    if (result.type == SearchResultType.job) {
                      final Job job = result.job!;
                      return JobCard(job: job);
                    } else if (result.type == SearchResultType.freelancer) {
                      final UserProfile freelancer = result.freelancer!;
                      return FreelancerCard(freelancer: freelancer);
                    }
                    return const SizedBox.shrink(); // Should not happen
                  },
                ),
    );
  }
}
