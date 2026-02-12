import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cycleapp/src/data/models/blog_post_model.dart';
import 'package:cycleapp/src/data/repositories/blog_repository.dart';

part 'blog_state.dart';

class BlogCubit extends Cubit<BlogState> {
  final IBlogRepository _blogRepository;

  BlogCubit({required IBlogRepository blogRepository})
      : _blogRepository = blogRepository,
        super(BlogInitial());

  Future<void> loadPosts() async {
    emit(BlogLoading());

    try {
      // Seed initial posts if needed
      await _blogRepository.seedInitialPosts();

      // Load posts
      final posts = await _blogRepository.getPosts();
      emit(BlogLoaded(posts: posts));
    } catch (e) {
      emit(BlogError('Error al cargar los artículos: ${e.toString()}'));
    }
  }

  void filterByCategory(BlogCategory? category) {
    final currentState = state;
    if (currentState is BlogLoaded) {
      emit(BlogLoaded(
        posts: currentState.posts,
        selectedCategory: category,
      ));
    }
  }

  Future<void> searchPosts(String query) async {
    final currentState = state;
    if (currentState is BlogLoaded) {
      if (query.isEmpty) {
        emit(BlogLoaded(posts: currentState.posts));
        return;
      }

      try {
        final results = await _blogRepository.searchPosts(query);
        emit(BlogLoaded(posts: results));
      } catch (e) {
        emit(BlogError('Error en la búsqueda: ${e.toString()}'));
      }
    }
  }

  Future<void> refresh() async {
    try {
      final posts = await _blogRepository.getPosts();
      final currentState = state;
      BlogCategory? currentCategory;

      if (currentState is BlogLoaded) {
        currentCategory = currentState.selectedCategory;
      }

      emit(BlogLoaded(posts: posts, selectedCategory: currentCategory));
    } catch (e) {
      emit(BlogError('Error al actualizar: ${e.toString()}'));
    }
  }
}
