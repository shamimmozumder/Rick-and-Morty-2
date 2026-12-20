import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../models/character_model.dart';
import '../repositories/character_repository.dart';
import '../services/character_api_service.dart';

final characterApiServiceProvider =
Provider<CharacterApiService>((ref) {
  return CharacterApiService();
});

final characterRepositoryProvider =
Provider<CharacterRepository>((ref) {
  final apiService = ref.watch(characterApiServiceProvider);

  return CharacterRepository(
    apiService: apiService,
  );
});

final characterViewModelProvider =
NotifierProvider<CharacterViewModel,
    PagingState<int, CharacterModel>>(
  CharacterViewModel.new,
);

class CharacterViewModel
    extends Notifier<PagingState<int, CharacterModel>> {

  String _searchQuery = '';
  String? _statusFilter;

  int _requestGeneration = 0;

  String? get selectedStatus => _statusFilter;

  @override
  PagingState<int, CharacterModel> build() {
    return const PagingState<int, CharacterModel>.initial();
  }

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
        status: _statusFilter,
      );

      if (requestGeneration != _requestGeneration) {
        return;
      }

      state = state.copyWith(
        pages: [
          ...state.pages,
          response.results,
        ],
        keys: [
          ...state.keys,
          nextPageKey,
        ],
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

  Future<void> searchCharacters(String query) async {
    _searchQuery = query.trim();

    _requestGeneration++;

    state = const PagingState<int, CharacterModel>.initial();

    await fetchNextPage();
  }

  Future<void> setStatusFilter(String? status) async {
    _statusFilter = status;

    _requestGeneration++;

    state = const PagingState<int, CharacterModel>.initial();

    await fetchNextPage();
  }

  Future<void> refreshCharacters() async {
    _requestGeneration++;

    state = const PagingState<int, CharacterModel>.initial();

    await fetchNextPage();
  }
}
