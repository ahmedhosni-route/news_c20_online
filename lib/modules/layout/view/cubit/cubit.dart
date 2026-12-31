import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:news_c20_online/modules/layout/view/cubit/states.dart';

import '../../../../core/categorise/app_categories.dart';
import '../../data/models/news_response.dart';
import '../../data/models/sources_response.dart';
import '../../data/repo/repo.dart';


@injectable
class LayoutCubit extends Cubit<LayoutState> {
  LayoutCubit(this.repo) : super(InitState());

  AppCategory? selectedCategory;
  Sources? selectedSource;

  List<Sources> sources = [];
  List<Articles> articles = [];

  Repo repo;

  void onChanceCategory(AppCategory category) {
    selectedCategory = category;
    getSources();
    emit(ChangeCategoryState());
  }

  void goToHome() {
    selectedCategory = null;
    sources = [];
    articles = [];
    selectedSource = null;
    emit(GoToHomeState());
  }

  void onChangeSource(Sources source) {
    selectedSource = source;
    articles = [];
    getNews();
    emit(ChangeSourceState());
  }

  Future<void> getSources() async {
    emit(GetSourceLoadingState());
    try {
      sources = await repo.getSources(selectedCategory!.id);
      selectedSource = sources.first;
      getNews();
      emit(GetSourceSuccessState());
    } catch (e) {
      getNews();
      emit(GetSourceErrorState(e.toString()));
      print(e.toString());
    }
  }

  int page = 1;
  bool hasMore = true;
  bool loadingMore = false;
  int _request = 0;

  Future<void> getNews() async {
    final request = ++_request;
    page = 1;
    hasMore = true;
    loadingMore = false;
    emit(GetNewsLoadingState());
    try {
      final result = await repo.getNews(selectedSource?.id ?? "", page);
      if (request != _request) return;
      articles = result;
      // NewsAPI free plan: 100 results max (5 pages)
      hasMore = result.length == 20;
      emit(GetNewsSuccessState());
    } catch (e) {
      if (request != _request) return;
      emit(GetNewsErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future<void> loadMore() async {
    if (loadingMore || !hasMore) return;
    final request = _request;
    loadingMore = true;
    emit(GetNewsSuccessState());
    try {
      final result = await repo.getNews(selectedSource?.id ?? "", page + 1);
      if (request != _request) return;
      page++;
      articles = [...articles, ...result];
      hasMore = result.length == 20 && page < 5;
    } catch (e) {
      print(e.toString());
    }
    if (request != _request) return;
    loadingMore = false;
    emit(GetNewsSuccessState());
  }
}