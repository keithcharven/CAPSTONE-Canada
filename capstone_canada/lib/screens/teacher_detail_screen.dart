import 'package:flutter/material.dart';
import '../models/evaluation.dart';
import '../models/teacher.dart';
import '../services/evaluation_service.dart';
import '../widgets/evaluation_card.dart';
import 'evaluation_form_screen.dart';

class TeacherDetailScreen extends StatefulWidget {
  final Teacher teacher;

  const TeacherDetailScreen({super.key, required this.teacher});

  @override
  State<TeacherDetailScreen> createState() => _TeacherDetailScreenState();
}

class _TeacherDetailScreenState extends State<TeacherDetailScreen> {
  final _evaluationService = EvaluationService();
  List<Evaluation> _reviews = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final all = await _evaluationService.fetchEvaluations();
      if (!mounted) return;
      setState(() {
        _reviews =
            all.where((e) => e.teacherId == widget.teacher.id).toList();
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

  Future<void> _confirmDelete(String evaluationId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Evaluation'),
        content: const Text('Are you sure you want to delete this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _evaluationService.deleteEvaluation(evaluationId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evaluation deleted.')),
      );
      _loadReviews();
    }
  }

  @override
  Widget build(BuildContext context) {
    final avg = _reviews.isEmpty
        ? 0.0
        : _reviews.map((e) => e.rating).reduce((a, b) => a + b) /
            _reviews.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.teacher.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      color: Colors.blue.shade50,
                      child: Column(
                        children: [
                          Text(
                            widget.teacher.subject,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 32,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _reviews.isEmpty
                                    ? 'N/A'
                                    : avg.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${_reviews.length} anonymous evaluation${_reviews.length == 1 ? '' : 's'}',
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _reviews.isEmpty
                          ? const Center(
                              child: Text(
                                'No evaluations yet. Be the first to rate!',
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadReviews,
                              child: ListView.builder(
                                itemCount: _reviews.length,
                                itemBuilder: (context, index) {
                                  final review = _reviews[index];
                                  return EvaluationCard(
                                    evaluation: review,
                                    onEdit: () async {
                                      final updated = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EvaluationFormScreen(
                                            teacher: widget.teacher,
                                            existingEvaluation: review,
                                          ),
                                        ),
                                      );
                                      if (updated == true) {
                                        _loadReviews();
                                      }
                                    },
                                    onDelete: () =>
                                        _confirmDelete(review.id),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  EvaluationFormScreen(teacher: widget.teacher),
            ),
          );
          if (added == true) {
            _loadReviews();
          }
        },
        icon: const Icon(Icons.rate_review),
        label: const Text('Add Review'),
      ),
    );
  }
}