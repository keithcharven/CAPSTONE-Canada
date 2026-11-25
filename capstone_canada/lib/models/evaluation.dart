class Evaluation {
  final String id;
  final String teacherId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Evaluation({
    required this.id,
    required this.teacherId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Evaluation.fromJson(String id, Map<String, dynamic> json) {
    return Evaluation(
      id: id,
      teacherId: json['teacherId'] ?? '',
      rating: (json['rating'] ?? 0).toInt(),
      comment: json['comment'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teacherId': teacherId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}