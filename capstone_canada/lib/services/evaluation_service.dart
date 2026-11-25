import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/evaluation.dart';

class EvaluationService {
  static const String _baseUrl =
      'canada-capstone-6177e-default-rtdb.asia-southeast1.firebasedatabase.app';

  Future<List<Evaluation>> fetchEvaluations() async {
    final url = Uri.https(_baseUrl, 'evaluations.json');
    final response = await http.get(url);

    if (response.statusCode >= 400) {
      throw Exception('Failed to load evaluations.');
    }

    if (response.body == 'null') {
      return [];
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<Evaluation> loaded = [];

    data.forEach((id, item) {
      loaded.add(
        Evaluation.fromJson(id, Map<String, dynamic>.from(item)),
      );
    });

    loaded.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return loaded;
  }

  Future<Evaluation> addEvaluation({
    required String teacherId,
    required int rating,
    required String comment,
  }) async {
    final url = Uri.https(_baseUrl, 'evaluations.json');
    final now = DateTime.now();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'teacherId': teacherId,
        'rating': rating,
        'comment': comment.trim(),
        'createdAt': now.toIso8601String(),
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Failed to submit evaluation.');
    }

    final Map<String, dynamic> resData = json.decode(response.body);
    return Evaluation(
      id: resData['name'],
      teacherId: teacherId,
      rating: rating,
      comment: comment.trim(),
      createdAt: now,
    );
  }

  Future<void> updateEvaluation({
    required String evaluationId,
    required int rating,
    required String comment,
  }) async {
    final url = Uri.https(_baseUrl, 'evaluations/$evaluationId.json');
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'rating': rating,
        'comment': comment.trim(),
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Failed to update evaluation.');
    }
  }

  Future<void> deleteEvaluation(String evaluationId) async {
    final url = Uri.https(_baseUrl, 'evaluations/$evaluationId.json');
    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      throw Exception('Failed to delete evaluation.');
    }
  }
}