import 'gender.dart';

class PredictionSession {
  final String examCode;
  final int rank;

  final String? category;
  final Gender? gender;

  final bool rural;
  final bool localMedium;

  const PredictionSession({
    required this.examCode,
    required this.rank,
    this.category,
    this.gender,
    this.rural = false,
    this.localMedium = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'examCode': examCode,
      'rank': rank,
      'category': category,
      'gender': gender?.name,
      'rural': rural,
      'localMedium': localMedium,
    };
  }

  factory PredictionSession.fromJson(
    Map<String, dynamic> json,
  ) {
    return PredictionSession(
      examCode: json['examCode'],
      rank: json['rank'],
      category: json['category'],
      gender: json['gender'] != null
          ? Gender.values.firstWhere(
              (g) => g.name == json['gender'],
            )
          : null,
      rural: json['rural'] ?? false,
      localMedium:
          json['localMedium'] ?? false,
    );
  }
}