class CategoryModel {
  final String id;
  final String? name;
  final String? icon;
  final int? color;
  final bool? isDefault;
  final String? userId;

  CategoryModel({
    required this.id,
    this.name,
    this.icon,
    this.color,
    this.isDefault = false,
    this.userId,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      name: map['name'],
      icon: map['icon'],
      color: map['color'],
      isDefault: map['isDefault'],
      userId: map['userId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'icon': icon,
      'color': color,
      'isDefault': isDefault,
      'userId': userId,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    int? color,
    bool? isDefault,
    String? userId,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
      userId: userId ?? this.userId,
    );
  }
}
