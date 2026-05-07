import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String? userId;
  final String? title;
  final String? description;
  final double? amount;
  final String? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final int? categoryColor;
  final DateTime? date;
  final List<String>? imageUrls;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ExpenseModel({
    required this.id,
    this.userId,
    this.title,
    this.description,
    this.amount,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.date,
    this.imageUrls,
    this.createdAt,
    this.updatedAt,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      userId: data['userId'],
      title: data['title'],
      description: data['description'],
      amount: data['amount']?.toDouble(),
      categoryId: data['categoryId'],
      categoryName: data['categoryName'],
      categoryIcon: data['categoryIcon'],
      categoryColor: data['categoryColor'],
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : null,
      imageUrls: data['imageUrls'] != null
          ? List<String>.from(data['imageUrls'])
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'amount': amount,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'categoryIcon': categoryIcon,
      'categoryColor': categoryColor,
      'date': date != null ? Timestamp.fromDate(date!) : null,
      'imageUrls': imageUrls,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  ExpenseModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    double? amount,
    String? categoryId,
    String? categoryName,
    String? categoryIcon,
    int? categoryColor,
    DateTime? date,
    List<String>? imageUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      date: date ?? this.date,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
