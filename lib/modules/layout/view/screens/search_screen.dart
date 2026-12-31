import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repo/repo.dart';
import '../cubit/search_cubit.dart';
import '../widegts/article_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final cubit = SearchCubit(getIt<Repo>());
  final controller = TextEditingController();
  Timer? timer;

  // Debounce: wait 500ms after the user stops typing
  void onChanged(String value) {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 500), () {
      cubit.search(value);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.white),
    );

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                onChanged: onChanged,
                style: const TextStyle(color: AppColors.white),
                cursorColor: AppColors.white,
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: const TextStyle(color: AppColors.white),
                  prefixIcon: const Icon(Icons.search, color: AppColors.white),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.white),
                    onPressed: () {
                      if (controller.text.isEmpty) {
                        Navigator.pop(context);
                      } else {
                        timer?.cancel();
                        controller.clear();
                        cubit.search("");
                      }
                    },
                  ),
                  enabledBorder: border,
                  focusedBorder: border,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchState>(
                  bloc: cubit,
                  builder: (context, state) {
                    if (state.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.error != null || state.articles.isEmpty) {
                      return Center(
                        child: Text(
                          state.error ?? "No results",
                          style: const TextStyle(color: AppColors.white),
                        ),
                      );
                    }
                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.extentAfter < 300) {
                          cubit.loadMore();
                        }
                        return false;
                      },
                      child: ListView.separated(
                        itemCount:
                        state.articles.length +
                            (state.loadingMore ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (_, index) {
                          if (index == state.articles.length) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          return ArticleCard(article: state.articles[index]);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}