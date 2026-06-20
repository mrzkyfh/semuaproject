// Data models untuk panel admin (profiles, quiz levels/questions, statistik).

class AdminUserRow {
  final String id;
  final String email;
  final String? fullName;
  final String role;
  final DateTime? createdAt;

  const AdminUserRow({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  String get displayName {
    if (fullName != null && fullName!.trim().isNotEmpty) return fullName!;
    if (email.contains('@')) return email.split('@').first;
    return email;
  }

  factory AdminUserRow.fromMap(Map<String, dynamic> map) {
    return AdminUserRow(
      id: map['id'] as String? ?? '',
      email: map['email'] as String? ?? '(tanpa email)',
      fullName: map['full_name'] as String?,
      role: map['role'] as String? ?? 'user',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String)
          : null,
    );
  }
}

class QuizLevelRow {
  final int id;
  final String title;
  final String description;
  final String category;
  final int orderIndex;
  final bool isLocked;

  const QuizLevelRow({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.orderIndex,
    required this.isLocked,
  });

  factory QuizLevelRow.fromMap(Map<String, dynamic> map) {
    return QuizLevelRow(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      orderIndex: (map['order_index'] as num?)?.toInt() ?? 0,
      isLocked: map['is_locked'] as bool? ?? true,
    );
  }

  /// Map untuk insert/update (tanpa id, biar serial DB yang isi saat insert).
  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'category': category,
    'order_index': orderIndex,
    'is_locked': isLocked,
  };
}

class QuizQuestionRow {
  final String id;
  final int levelId;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String? explanation;
  final String difficulty;
  final int orderIndex;
  final String type;

  const QuizQuestionRow({
    required this.id,
    required this.levelId,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
    required this.orderIndex,
    this.explanation,
    this.type = 'multiple_choice',
  });

  factory QuizQuestionRow.fromMap(Map<String, dynamic> map) {
    final rawOptions = map['options'];
    final options = rawOptions is List
        ? rawOptions.map((e) => e.toString()).toList()
        : <String>[];
    return QuizQuestionRow(
      id: map['id'] as String? ?? '',
      levelId: (map['level_id'] as num?)?.toInt() ?? 0,
      question: map['question'] as String? ?? '',
      options: options,
      correctAnswerIndex: (map['correct_answer_index'] as num?)?.toInt() ?? 0,
      explanation: map['explanation'] as String?,
      difficulty: map['difficulty'] as String? ?? 'medium',
      orderIndex: (map['order_index'] as num?)?.toInt() ?? 0,
      type: map['type'] as String? ?? 'multiple_choice',
    );
  }

  Map<String, dynamic> toMap() => {
    'level_id': levelId,
    'question': question,
    'options': options,
    'correct_answer_index': correctAnswerIndex,
    'explanation': explanation,
    'difficulty': difficulty,
    'order_index': orderIndex,
    'type': type,
  };
}

class AdminStats {
  final int userCount;
  final int adminCount;
  final int wordCount;
  final int levelCount;
  final int questionCount;
  final int completedLevels;

  const AdminStats({
    required this.userCount,
    required this.adminCount,
    required this.wordCount,
    required this.levelCount,
    required this.questionCount,
    required this.completedLevels,
  });
}
