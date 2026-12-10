import '../../domain/entities/post.dart';

/// Wire format of a post. Converts to the domain [Post] with [toEntity] — the
/// model never leaves the data layer.
class PostModel {
  const PostModel({
    required this.id,
    required this.title,
    required this.body,
    this.userId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
    userId: json['userId'] as int?,
  );

  final int id;
  final String title;
  final String body;
  final int? userId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'userId': userId,
  };

  Post toEntity() => Post(id: id, title: title, body: body);
}
