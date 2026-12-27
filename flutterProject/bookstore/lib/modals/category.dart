class Category {
  final int category_id;
  final String category_name;
  final String icon_name;

  Category({
    required this.category_id,
    required this.category_name,
    required this.icon_name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      category_id: int.tryParse(json['category_id'].toString()) ?? 0,

      category_name: json['category_name']?.toString() ?? '',

      icon_name: json['icon_name']?.toString() ?? '',
    );
  }
}
