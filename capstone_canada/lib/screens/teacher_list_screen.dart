import 'package:flutter/material.dart';
import '../models/evaluation.dart';
import '../models/teacher.dart';
import '../services/evaluation_service.dart';
import '../widgets/teacher_card.dart';
import 'teacher_detail_screen.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  final _evaluationService = EvaluationService();
  List<Evaluation> _evaluations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEvaluations();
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
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Evaluations'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEvaluations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _loadEvaluations,
                  child: ListView.builder(
                    itemCount: dummyTeachers.length,
                    itemBuilder: (context, index) {
                      final teacher = dummyTeachers[index];
                      final teacherReviews = _evaluations
                          .where((e) => e.teacherId == teacher.id)
                          .toList();
                      final avg = teacherReviews.isEmpty
                          ? 0.0
                          : teacherReviews
                                  .map((e) => e.rating)
                                  .reduce((a, b) => a + b) /
                              teacherReviews.length;

                      return TeacherCard(
                        teacher: teacher,
                        averageRating: avg,
                        reviewCount: teacherReviews.length,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  TeacherDetailScreen(teacher: teacher),
                            ),
                          );
                          _loadEvaluations();
                        },
                      );
                    },
                  ),
                ),
    );
  }
}