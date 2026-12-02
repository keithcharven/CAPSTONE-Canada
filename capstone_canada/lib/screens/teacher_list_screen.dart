import 'package:flutter/material.dart';
import '../models/evaluation.dart';
import '../models/teacher.dart';
import '../services/evaluation_service.dart';
import '../widgets/teacher_card.dart';
import 'teacher_detail_screen.dart';

enum SortOption { name, highestRated, mostReviewed }

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  final _evaluationService = EvaluationService();
  final _searchController = TextEditingController();

  List<Evaluation> _evaluations = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  SortOption _sortOption = SortOption.name;

  @override
  void initState() {
    super.initState();
    _loadEvaluations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEvaluations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _evaluationService.fetchEvaluations();
      if (!mounted) return;
      setState(() {
        _evaluations = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load evaluations. Check your internet connection.';
        _isLoading = false;
      });
    }
  }

  double _getAverage(String teacherId) {
    final reviews = _evaluations.where((e) => e.teacherId == teacherId).toList();
    if (reviews.isEmpty) return 0.0;
    return reviews.map((e) => e.rating).reduce((a, b) => a + b) / reviews.length;
  }

  int _getReviewCount(String teacherId) {
    return _evaluations.where((e) => e.teacherId == teacherId).length;
  }

  List<Teacher> _getFilteredAndSortedTeachers() {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = dummyTeachers.where((t) {
      if (query.isEmpty) return true;
      return t.name.toLowerCase().contains(query) ||
          t.subject.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOption) {
        case SortOption.highestRated:
          final diff = _getAverage(b.id).compareTo(_getAverage(a.id));
          return diff != 0 ? diff : a.name.compareTo(b.name);
        case SortOption.mostReviewed:
          final diff = _getReviewCount(b.id).compareTo(_getReviewCount(a.id));
          return diff != 0 ? diff : a.name.compareTo(b.name);
        case SortOption.name:
          return a.name.compareTo(b.name);
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final teachers = _getFilteredAndSortedTeachers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Evaluations'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadEvaluations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadEvaluations,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search teacher or subject...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('A–Z'),
                              selected: _sortOption == SortOption.name,
                              onSelected: (_) =>
                                  setState(() => _sortOption = SortOption.name),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Highest Rated'),
                              selected: _sortOption == SortOption.highestRated,
                              onSelected: (_) => setState(
                                () => _sortOption = SortOption.highestRated,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Most Reviewed'),
                              selected: _sortOption == SortOption.mostReviewed,
                              onSelected: (_) => setState(
                                () => _sortOption = SortOption.mostReviewed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: teachers.isEmpty
                          ? const Center(
                              child: Text('No teachers match your search.'),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadEvaluations,
                              child: ListView.builder(
                                padding: const EdgeInsets.only(bottom: 16),
                                itemCount: teachers.length,
                                itemBuilder: (context, index) {
                                  final teacher = teachers[index];
                                  return TeacherCard(
                                    teacher: teacher,
                                    averageRating: _getAverage(teacher.id),
                                    reviewCount: _getReviewCount(teacher.id),
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              TeacherDetailScreen(
                                            teacher: teacher,
                                          ),
                                        ),
                                      );
                                      _loadEvaluations();
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }
}