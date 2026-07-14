class RoundRank {
  final int roundNo;
  final int opening;
  final int closing;

  const RoundRank({
    required this.roundNo,
    required this.opening,
    required this.closing,
  });

  Map<String, dynamic> toJson() {
    return {
      'roundNo': roundNo,
      'opening': opening,
      'closing': closing,
    };
  }

  factory RoundRank.fromJson(
    Map<String, dynamic> json,
  ) {
    return RoundRank(
      roundNo: json['roundNo'],
      opening: json['opening'],
      closing: json['closing'],
    );
  }
}