import 'dart:convert';

import 'package:dartz/dartz.dart' show Either, Left, Right;

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/storage/local_cache.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_remote_data_source.dart';
import '../models/post_model.dart';

/// Network first; the first page is cached so the list still opens offline
/// (cache-first pattern from the flutter-scalability skill, in miniature).
class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl(this._remote, this._cache);

  final PostRemoteDataSource _remote;
  final LocalCache _cache;
  static const _firstPageKey = 'example.posts.page1';

  @override
  Future<Either<Failure, List<Post>>> getPosts({
    required int page,
    required int pageSize,
  }) async {
    final result = await guard(
      () => _remote.fetchPosts(page: page, pageSize: pageSize),
    );
    return result.fold<Future<Either<Failure, List<Post>>>>(
      (failure) async {
        if (page == 1 && failure is ServerFailure && failure.isConnectivity) {
          final cached = await _readFirstPage();
          if (cached != null) return Right(cached);
        }
        return Left(failure);
      },
      (models) async {
        if (page == 1) {
          await _cache.write(
            _firstPageKey,
            jsonEncode(models.map((m) => m.toJson()).toList()),
          );
        }
        return Right(models.map((m) => m.toEntity()).toList());
      },
    );
  }

  Future<List<Post>?> _readFirstPage() async {
    final raw = await _cache.read(_firstPageKey);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>).toEntity())
          .toList();
    } catch (_) {
      await _cache.delete(_firstPageKey); // stale schema — drop it
      return null;
    }
  }
}
