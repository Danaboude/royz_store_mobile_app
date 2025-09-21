class Category {
  final int categoryId;
  final String nameEn;
  final String nameAr;
  final String? descriptionEn;
  final String? descriptionAr;

  Category({
    required this.categoryId,
    required this.nameEn,
    required this.nameAr,
    this.descriptionEn,
    this.descriptionAr,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    categoryId: json['category_id'],
    nameEn: json['name_en'] ?? '',
    nameAr: json['name_ar'] ?? '',
    descriptionEn: json['description_en'],
    descriptionAr: json['description_ar'],
  );
} 