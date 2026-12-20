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

  // Initial State
  @override
  PagingState<int, CharacterModel> build() {
    return const PagingState<int, CharacterModel>.initial();
  }


  // Load Next Page
  Future<void> fetchNextPage() async {

    // Prevent duplicate requests
    if (state.isLoading || !state.hasNextPage) {
      return;
    }

    // Get next page number
    final nextPageKey = state.nextIntPageKey;

    // Set loading state
    state = state.copyWith(
      isLoading: true,
      error: null,
    );

    try {

      // Get Repository
      final repository = ref.read(characterRepositoryProvider);

      // API request
      final response = await repository.getCharacters(
        page: nextPageKey,
      );

      // Update state with new characters
      state = state.copyWith(
        pages: [...state.pages, response.results],
        keys: [...state.keys, nextPageKey],
        hasNextPage: response.info.next != null,
        isLoading: false,
      );

    } catch (error) {

      // Handle error
      state = state.copyWith(
        error: error,
        isLoading: false,
      );
    }
  }


  // Refresh Character List
  Future<void> refreshCharacters() async {

    // Reset pagination state
    state = const PagingState<int, CharacterModel>.initial();

    // Load first page again
    await fetchNextPage();
  }
}
