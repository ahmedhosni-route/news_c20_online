import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/news_response.dart';
import '../../data/repo/repo.dart';

class SearchState {
  final List<Articles> articles;
  final bool loading;
  final bool loadingMore;
  final String? error;

  SearchState({
    this.articles = const [],
    this.loading = false,
    this.loadingMore = false,
    this.error,
  });
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this.repo) : super(SearchState());

  final Repo repo;
  String _query = "";
  int _page = 1;
  bool _hasMore = false;
  int _request = 0;

  Future<void> search(String query) async {
    _query = query.trim();
    final request = ++_request;
    _page = 1;
    _hasMore = false;
    if (_query.isEmpty) {
      emit(SearchState());
      return;
    }
    emit(SearchState(loading: true));
    try {
      final result = await repo.searchNews(_query, _page);
      if (isClosed || request != _request) return;
      _hasMore = result.length == 20;
      emit(SearchState(articles: result));
    } catch (e) {
      if (isClosed || request != _request) return;
      emit(SearchState(error: "Something went wrong"));
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !_hasMore) return;
    final request = _request;
    final old = state.articles;
    emit(SearchState(articles: old, loadingMore: true));
    try {
      final result = await repo.searchNews(_query, _page + 1);
      if (isClosed || request != _request) return;
      _page++;
      _hasMore = result.length == 20 && _page < 5;
      emit(SearchState(articles: [...old, ...result]));
    } catch (e) {
      if (isClosed || request != _request) return;
      emit(SearchState(articles: old));
    }
  }
}