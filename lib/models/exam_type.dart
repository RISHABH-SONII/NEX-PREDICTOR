import 'category.dart';

class ExamType {
  final int id;
  final String code;
  final String name;
  final String rankLabel;

  final bool requiresCategory;
  final bool requiresGender;
  final bool requiresRural;
  final bool requireLocalMedium;

  final List<Category> categories;

  const ExamType({
    required this.id,
    required this.code,
    required this.name,
    required this.rankLabel,
    required this.requiresCategory,
    required this.requiresGender,
    required this.requiresRural,
    required this.requireLocalMedium,
    required this.categories,
  });

  factory ExamType.fromJson(
    Map<String, dynamic> json,
  ) {
    return ExamType(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      rankLabel: json['rankLabel'],
      requiresCategory: json['requiresCategory'],
      requiresGender: json['requiresGender'],
      requiresRural: json['requiresRural'],
      requireLocalMedium:
          json['requireLocalMedium'],
      categories: (json['categories'] as List<dynamic>)
          .map(
            (item) => Category.fromJson(item),
          )
          .toList(),
    );
  }
}