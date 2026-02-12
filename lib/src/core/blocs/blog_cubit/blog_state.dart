part of 'blog_cubit.dart';

abstract class BlogState extends Equatable {
  const BlogState();

  @override
  List<Object?> get props => [];
}

class BlogInitial extends BlogState {}

class BlogLoading extends BlogState {}

class BlogLoaded extends BlogState {
  final List<BlogPostModel> posts;
  final BlogCategory? selectedCategory;

  const BlogLoaded({
    required this.posts,
    this.selectedCategory,
  });

  List<BlogPostModel> get filteredPosts {
    if (selectedCategory == null) return posts;
    return posts.where((p) => p.category == selectedCategory).toList();
  }

  @override
  List<Object?> get props => [posts, selectedCategory];
}

class BlogError extends BlogState {
  final String message;

  const BlogError(this.message);

  @override
  List<Object?> get props => [message];
}
