class QuestionModel {
  final List<Category> verites;
  final List<Category> actions;

  QuestionModel({
    required this.verites,
    required this.actions,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      verites: (json['verites'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
      actions: (json['actions'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
    );
  }
}

class Category {
  final String niveau;
  final List<String> questions;
  final List<String> defis;

  Category({
    required this.niveau,
    required this.questions,
    required this.defis,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      niveau: json['niveau'],
      questions: List<String>.from(json['questions'] ?? []),
      defis: List<String>.from(json['defis'] ?? []),
    );
  }
}