class Category {
  final String code;
  final String name;

  const Category({
    required this.code,
    required this.name,
  });

  factory Category.fromJson(
    Map<String, dynamic> json,
  ) {
    return Category(
      code: json['code'],
      name: json['name'],
    );
  }
}