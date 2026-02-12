import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/blog_cubit/blog_cubit.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/data/models/blog_post_model.dart';

@RoutePage()
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BlogCubit>.value(
      value: sl<BlogCubit>()..loadPosts(),
      child: const _ExploreContent(),
    );
  }
}

class _ExploreContent extends StatelessWidget {
  const _ExploreContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhiteColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildCategoryFilter(context),
            Expanded(
              child: _buildBlogList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explorar',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: kCustomPurple,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Artículos sobre salud femenina',
            style: TextStyle(
              fontSize: 14.sp,
              color: kCustomGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    return BlocBuilder<BlogCubit, BlogState>(
      builder: (context, state) {
        BlogCategory? selectedCategory;
        if (state is BlogLoaded) {
          selectedCategory = state.selectedCategory;
        }

        return SizedBox(
          height: 45.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: [
              _CategoryChip(
                label: 'Todos',
                isSelected: selectedCategory == null,
                onTap: () => context.read<BlogCubit>().filterByCategory(null),
              ),
              ...BlogCategory.values.map((category) => _CategoryChip(
                    label: category.displayName,
                    isSelected: selectedCategory == category,
                    onTap: () =>
                        context.read<BlogCubit>().filterByCategory(category),
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBlogList(BuildContext context) {
    return BlocBuilder<BlogCubit, BlogState>(
      builder: (context, state) {
        if (state is BlogLoading || state is BlogInitial) {
          return const Center(
            child: CircularProgressIndicator(color: kPink),
          );
        }

        if (state is BlogError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48.w, color: kCustomGrey),
                SizedBox(height: 16.h),
                Text(
                  state.message,
                  style: TextStyle(color: kCustomGrey, fontSize: 14.sp),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => context.read<BlogCubit>().loadPosts(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (state is BlogLoaded) {
          final posts = state.filteredPosts;

          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.article_outlined, size: 48.w, color: kCustomGrey),
                  SizedBox(height: 16.h),
                  Text(
                    'No hay artículos disponibles',
                    style: TextStyle(color: kCustomGrey, fontSize: 14.sp),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: kPink,
            onRefresh: () => context.read<BlogCubit>().refresh(),
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final post = posts[index];
                if (index == 0) {
                  return _FeaturedPostCard(post: post);
                }
                return _PostCard(post: post);
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? kPink : kLightPink.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: isSelected ? kPink : kLightPink,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? kWhiteColor : kCustomPurple,
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedPostCard extends StatelessWidget {
  final BlogPostModel post;

  const _FeaturedPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openPostDetail(context, post),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Container(
                height: 180.h,
                width: double.infinity,
                color: kLightPink,
                child: post.imageUrl.isNotEmpty
                    ? Image.network(
                        post.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                      )
                    : _buildPlaceholderImage(),
              ),
              // Content
              Container(
                padding: EdgeInsets.all(16.w),
                color: kWhiteColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: kLightPink,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            post.category.displayName,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: kCustomPurple,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.access_time,
                          size: 14.w,
                          color: kCustomGrey,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${post.readTimeMinutes} min',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: kCustomGrey,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      post.title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: kCustomPurple,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      post.summary,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: kCustomGrey,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: kLightPink,
      child: Center(
        child: Icon(
          Icons.article_outlined,
          size: 48.w,
          color: kPink.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final BlogPostModel post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openPostDetail(context, post),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: kLightPink, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 90.w,
                height: 90.w,
                color: kLightPink,
                child: post.imageUrl.isNotEmpty
                    ? Image.network(
                        post.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                      )
                    : _buildPlaceholderImage(),
              ),
            ),
            SizedBox(width: 12.w),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: kLightPink,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          post.category.displayName,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: kCustomPurple,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${post.readTimeMinutes} min',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: kCustomGrey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    post.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: kCustomPurple,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    post.summary,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: kCustomGrey,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: kLightPink,
      child: Center(
        child: Icon(
          Icons.article_outlined,
          size: 32.w,
          color: kPink.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

void _openPostDetail(BuildContext context, BlogPostModel post) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _PostDetailScreen(post: post),
    ),
  );
}

class _PostDetailScreen extends StatelessWidget {
  final BlogPostModel post;

  const _PostDetailScreen({required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhiteColor,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 250.h,
            pinned: true,
            backgroundColor: kWhiteColor,
            leading: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: kWhiteColor.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back, color: kCustomPurple, size: 20.w),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: post.imageUrl.isNotEmpty
                  ? Image.network(
                      post.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                    )
                  : _buildPlaceholderImage(),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category and read time
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: kLightPink,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          post.category.displayName,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: kCustomPurple,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Icon(
                        Icons.access_time,
                        size: 16.w,
                        color: kCustomGrey,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${post.readTimeMinutes} min de lectura',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: kCustomGrey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  // Title
                  Text(
                    post.title,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: kCustomPurple,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // Summary
                  Text(
                    post.summary,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: kCustomGrey,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Divider
                  Container(
                    height: 2,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: kPink,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Content
                  _buildContent(post.content),
                  SizedBox(height: 32.h),
                  // Tags
                  if (post.tags.isNotEmpty) ...[
                    Text(
                      'Temas relacionados',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: kCustomPurple,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: post.tags.map((tag) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: kLightPink.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: kLightPink),
                          ),
                          child: Text(
                            '#$tag',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: kPink,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: kLightPink,
      child: Center(
        child: Icon(
          Icons.article_outlined,
          size: 64.w,
          color: kPink.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildContent(String content) {
    final lines = content.split('\n');
    List<Widget> widgets = [];

    for (final line in lines) {
      if (line.startsWith('# ')) {
        // H1 Header
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
            child: Text(
              line.substring(2),
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: kCustomPurple,
              ),
            ),
          ),
        );
      } else if (line.startsWith('## ')) {
        // H2 Header
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
            child: Text(
              line.substring(3),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: kCustomPurple,
              ),
            ),
          ),
        );
      } else if (line.startsWith('### ')) {
        // H3 Header
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: 16.h, bottom: 6.h),
            child: Text(
              line.substring(4),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: kCustomPurple,
              ),
            ),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('• ')) {
        // Bullet point
        widgets.add(
          Padding(
            padding: EdgeInsets.only(left: 8.w, top: 4.h, bottom: 4.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•  ',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: kPink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: kCustomBlack,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (line.startsWith('**') && line.endsWith('**')) {
        // Bold text
        widgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Text(
              line.replaceAll('**', ''),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: kCustomBlack,
                height: 1.6,
              ),
            ),
          ),
        );
      } else if (line.startsWith('---')) {
        // Divider
        widgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Divider(color: kLightGrey),
          ),
        );
      } else if (line.isEmpty) {
        // Empty line - add spacing
        widgets.add(SizedBox(height: 8.h));
      } else {
        // Regular paragraph
        widgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Text(
              line,
              style: TextStyle(
                fontSize: 14.sp,
                color: kCustomBlack,
                height: 1.7,
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}
