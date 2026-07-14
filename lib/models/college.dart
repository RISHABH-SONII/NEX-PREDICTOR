import 'package:nexpredictor/models/round_rank.dart';

class College {
  final String name;
  final String state;
  final String branch;
  final String type; // NIT, IIIT, GFTI, Central University, Others
  final String probability; // HIGH, MEDIUM, LOW
  final int closingRank;
  final double avgPackage;
  final double highestPackage;
  final double placementRate;
  final int seats;
  final List<RoundRank> roundRanks;

  const College({
    required this.name,
    required this.state,
    required this.branch,
    required this.type,
    required this.probability,
    required this.closingRank,
    required this.avgPackage,
    required this.highestPackage,
    required this.placementRate,
    required this.seats,
    required this.roundRanks,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'state': state,
      'branch': branch,
      'type': type,
      'probability': probability,
      'closingRank': closingRank,
      'avgPackage': avgPackage,
      'highestPackage': highestPackage,
      'placementRate': placementRate,
      'seats': seats,
      'roundRanks': roundRanks
          .map((roundRank) => roundRank.toJson())
          .toList(),
    };
  }

  factory College.fromJson(
    Map<String, dynamic> json,
  ) {
    return College(
      name: json['name'],
      state: json['state'],
      branch: json['branch'],
      type: json['type'],
      probability: json['probability'],
      closingRank: json['closingRank'],
      avgPackage: (json['avgPackage'] as num).toDouble(),
      highestPackage: (json['highestPackage'] as num).toDouble(),
      placementRate: (json['placementRate'] as num).toDouble(),
      seats: json['seats'],
      roundRanks: (json['roundRanks'] as List)
          .map(
            (item) => RoundRank.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}