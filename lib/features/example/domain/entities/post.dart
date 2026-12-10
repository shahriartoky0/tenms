import 'package:equatable/equatable.dart';

/// Domain entity — plain Dart, no JSON, no Flutter. The UI and use cases only
/// ever see this, never the data-layer model.
///
/// The `example` feature is a working reference for the layering
/// (data → domain → presentation → di). Copy its shape, then delete it
/// (remove `setupExampleDependencies()` from core/di/injection.dart and its
/// routes from app/router.dart) — or run `create_app feature <name>`.
class Post extends Equatable {
  const Post({required this.id, required this.title, required this.body});

  final int id;
  final String title;
  final String body;

  @override
  List<Object?> get props => [id, title, body];
}
