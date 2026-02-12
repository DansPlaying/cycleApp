import 'package:cloud_firestore/cloud_firestore.dart';

/// Categories for blog posts
enum BlogCategory {
  menstrualHealth,
  nutrition,
  exercise,
  mentalHealth,
  fertility,
  general,
}

extension BlogCategoryExtension on BlogCategory {
  String get displayName {
    switch (this) {
      case BlogCategory.menstrualHealth:
        return 'Salud Menstrual';
      case BlogCategory.nutrition:
        return 'Nutrición';
      case BlogCategory.exercise:
        return 'Ejercicio';
      case BlogCategory.mentalHealth:
        return 'Salud Mental';
      case BlogCategory.fertility:
        return 'Fertilidad';
      case BlogCategory.general:
        return 'General';
    }
  }

  String get icon {
    switch (this) {
      case BlogCategory.menstrualHealth:
        return 'water_drop';
      case BlogCategory.nutrition:
        return 'restaurant';
      case BlogCategory.exercise:
        return 'fitness_center';
      case BlogCategory.mentalHealth:
        return 'psychology';
      case BlogCategory.fertility:
        return 'favorite';
      case BlogCategory.general:
        return 'article';
    }
  }
}

/// Model representing a blog post
class BlogPostModel {
  final String id;
  final String title;
  final String summary;
  final String content;
  final BlogCategory category;
  final String imageUrl;
  final DateTime publishedAt;
  final DateTime? updatedAt;
  final bool isPublished;
  final int readTimeMinutes;
  final List<String> tags;

  const BlogPostModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.imageUrl,
    required this.publishedAt,
    this.updatedAt,
    this.isPublished = true,
    this.readTimeMinutes = 5,
    this.tags = const [],
  });

  factory BlogPostModel.fromMap(Map<String, dynamic> map, String id) {
    return BlogPostModel(
      id: id,
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      content: map['content'] ?? '',
      category: BlogCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => BlogCategory.general,
      ),
      imageUrl: map['imageUrl'] ?? '',
      publishedAt: (map['publishedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      isPublished: map['isPublished'] ?? true,
      readTimeMinutes: map['readTimeMinutes'] ?? 5,
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'summary': summary,
      'content': content,
      'category': category.name,
      'imageUrl': imageUrl,
      'publishedAt': Timestamp.fromDate(publishedAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isPublished': isPublished,
      'readTimeMinutes': readTimeMinutes,
      'tags': tags,
    };
  }

  BlogPostModel copyWith({
    String? id,
    String? title,
    String? summary,
    String? content,
    BlogCategory? category,
    String? imageUrl,
    DateTime? publishedAt,
    DateTime? updatedAt,
    bool? isPublished,
    int? readTimeMinutes,
    List<String>? tags,
  }) {
    return BlogPostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPublished: isPublished ?? this.isPublished,
      readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
      tags: tags ?? this.tags,
    );
  }
}
