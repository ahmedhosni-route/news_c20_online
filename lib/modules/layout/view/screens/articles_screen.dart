import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_c20_online/modules/layout/view/cubit/cubit.dart';
import 'package:news_c20_online/modules/layout/view/cubit/states.dart';

import '../../../../core/theme/app_colors.dart';
import '../widegts/article_card.dart';

class ArticlesScreen extends StatelessWidget {
  ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<LayoutCubit, LayoutState>(
          buildWhen: (previous, current) {
            return current is GetSourceErrorState ||
                current is GetSourceLoadingState ||
                current is GetSourceSuccessState;
          },
          builder: (context, state) {
            var cubit = BlocProvider.of<LayoutCubit>(context);
            if (state is GetSourceSuccessState) {
              return DefaultTabController(
                length: cubit.sources.length,
                child: TabBar(
                  onTap: (value) {
                    cubit.onChangeSource(cubit.sources[value]);
                  },
                  dividerColor: Colors.transparent,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicatorColor: AppColors.white,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.white,
                  tabs: cubit.sources.map((e) {
                    return Tab(text: e.name ?? "");
                  }).toList(),
                ),
              );
            } else if (state is GetSourceLoadingState) {
              return Center(child: CircularProgressIndicator());
            } else if (state is GetSourceErrorState) {
              return Center(
                child: Text(state.error, style: TextStyle(color: Colors.white)),
              );
            } else {
              return SizedBox();
            }
          },
        ),

        BlocBuilder<LayoutCubit, LayoutState>(
          buildWhen: (previous, current) {
            return current is GetNewsSuccessState ||
                current is GetNewsLoadingState ||
                current is GetNewsErrorState;
          },
          builder: (context, state) {
            var cubit = BlocProvider.of<LayoutCubit>(context);
            if (state is GetNewsSuccessState) {
              return Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.extentAfter < 300) {
                      cubit.loadMore();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    key: ValueKey(cubit.selectedSource?.id),
                    padding: const EdgeInsets.all(16),
                    itemCount:
                    cubit.articles.length + (cubit.loadingMore ? 1 : 0),
                    separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      if (index == cubit.articles.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ArticleCard(article: cubit.articles[index]);
                    },
                  ),
                ),
              );
            } else if (state is GetNewsLoadingState) {
              return Center(child: CircularProgressIndicator());
            } else if (state is GetNewsErrorState) {
              return Center(
                child: Text(state.error, style: TextStyle(color: Colors.white)),
              );
            } else {
              return SizedBox();
            }
          },
        ),
      ],
    );
  }
}