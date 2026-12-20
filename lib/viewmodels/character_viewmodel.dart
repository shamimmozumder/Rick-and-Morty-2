import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../models/character_model.dart';
import '../repositories/character_repository.dart';
import '../services/character_api_service.dart';

// 1. API Service Provider
final characterApiServiceProvider =
Provider<CharacterApiService>((ref) {
  return CharacterApiService();
});

// 2. Repository Provider
final characterRepositoryProvider =
Provider<CharacterRepository>((ref) {
  final apiService = ref.watch(characterApiServiceProvider);

  return CharacterRepository(
    apiService: apiService,
  );
});

// 3. Character ViewModel Provider
final characterViewModelProvider =
NotifierProvider<CharacterViewModel,
    PagingState<int, CharacterModel>>(
  CharacterViewModel.new,
);

// 4. Character ViewModel
class CharacterViewModel
    extends Notifier<PagingState<int, CharacterModel>> {

  // Current search query
  String _searchQuery = '';

  // Prevent old requests from overwriting newer search results
  int _requestGeneration = 0;

  // Initial state
  @override
  PagingState<int, CharacterModel> build() {
    return const PagingState<int, CharacterModel>.initial();
  }

  // 5. Load next page
  Future<void> fetchNextPage() async {

    if (state.isLoading || !state.hasNextPage) {
      return;
    }

    final requestGeneration = _requestGeneration;
    final nextPageKey = state.nextIntPageKey;

    state = state.copyWith(
      isLoading: true,
      error: null,
    );

    try {
      final repository = ref.read(characterRepositoryProvider);

      final response = await repository.getCharacters(
        page: nextPageKey,
        name: _searchQuery.isEmpty ? null : _searchQuery,
      );

      // Ignore response from an older search request
      if (requestGeneration != _requestGeneration) {
        return;
      }

      state = state.copyWith(
        pages: [...state.pages, response.results],
        keys: [...state.keys, nextPageKey],
        hasNextPage: response.info.next != null,
        isLoading: false,
      );

    } catch (error) {

      if (requestGeneration != _requestGeneration) {
        return;
      }

      state = state.copyWith(
        error: error,
        isLoading: false,
      );
    }
  }

  // 6. Search characters
  Future<void> searchCharacters(String query) async {

    _searchQuery = query.trim();

    // Increase generation to invalidate older requests
    _requestGeneration++;

    // Reset previous pagination data
    state = const PagingState<int, CharacterModel>.initial();

    // Fetch first page of search results
    await fetchNextPage();
  }

  // 7. Refresh characters
  Future<void> refreshCharacters() async {

    // Invalidate previous requests
    _requestGeneration++;

    // Reset pagination
    state = const PagingState<int, CharacterModel>.initial();

    // Load first page using current search query
    await fetchNextPage();
  }
}
