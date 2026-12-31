import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/api_service.dart';

abstract class RemoteDataSource {
  Future<Response> getNews(String sourceId, int page);

  Future<Response> searchNews(String query, int page);

  Future<Response> getSources(String categoryId);
}


@Injectable(as: RemoteDataSource)
class RemoteDataSourceImp extends RemoteDataSource{
  ApiService apiService;
  RemoteDataSourceImp(this.apiService);

  @override
  Future<Response<dynamic>> getNews(String sourceId, int page) {
    return apiService.dio.get(
      "everything",
      queryParameters: {"sources": sourceId, "pageSize": 20, "page": page},
    );
  }

  @override
  Future<Response<dynamic>> getSources(String categoryId) {
    return apiService.dio.get("top-headlines/sources",queryParameters: {
      "category":categoryId
    });
  }

  @override
  Future<Response<dynamic>> searchNews(String query, int page) {
    return apiService.dio.get(
      "everything",
      queryParameters: {"q": query, "pageSize": 20, "page": page},
    );
  }

}