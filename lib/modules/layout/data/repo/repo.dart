import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:news_c20_online/modules/layout/data/data_source/local_data_source.dart';
import 'package:news_c20_online/modules/layout/data/data_source/remote_data_source.dart';

import '../models/news_response.dart';
import '../models/sources_response.dart';

abstract class Repo {
  Future<List<Articles>> getNews(String sourceId, int page);

  Future<List<Articles>> searchNews(String query, int page);

  Future<List<Sources>> getSources(String categoryId);
}


@Injectable(as:  Repo)

class RepoImp implements Repo {
  RemoteDataSource remoteDataSource ;
  LocalDataSource localDataSource ;

  RepoImp(this.localDataSource , this.remoteDataSource);

  @override
  Future<List<Articles>> getNews(String sourceId, int page) async {
    final bool isConnected = await InternetConnection().hasInternetAccess;
    try {
      if (isConnected) {
        var response = await remoteDataSource.getNews(sourceId, page);
        if (response.statusCode == 200) {
          if (page == 1) await localDataSource.saveNews(response.data);
          var data = NewsResponse.fromJson(response.data);
          return data.articles ?? [];
        } else {
          throw response.data["message"];
        }
      } else {
        if (page > 1) return [];
        var response = await localDataSource.getNews();
        var data = NewsResponse.fromJson(response);
        return data.articles ?? [];
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Sources>> getSources(String categoryId) async {
    try {
      var response = await remoteDataSource.getSources(categoryId);
      if (response.statusCode == 200) {
        var data = SourcesResponse.fromJson(response.data);
        return data.sources ?? [];
      } else {
        throw response.data["message"];
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Articles>> searchNews(String query, int page) async {
    final response = await remoteDataSource.searchNews(query, page);
    return NewsResponse.fromJson(response.data).articles ?? [];
  }
}