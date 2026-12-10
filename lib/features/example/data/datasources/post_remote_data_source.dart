import '../../../../core/base/base_remote_datasource.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/post_model.dart';

class PostRemoteDataSource extends BaseRemoteDataSource {
  PostRemoteDataSource(super.dio);

  Future<List<PostModel>> fetchPosts({
    required int page,
    required int pageSize,
  }) async {
    final res = await callApi(
      dio.get<List<dynamic>>(
        ApiEndpoints.posts,
        queryParameters: {'_page': page, '_limit': pageSize},
      ),
    );
    return parse(
      res.data,
      (data) => (data! as List)
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
