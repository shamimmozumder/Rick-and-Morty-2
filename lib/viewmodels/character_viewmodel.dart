import 'package:flutter_riverpod/flutter_riverpod.dart';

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
AsyncNotifierProvider<CharacterViewModel, List<CharacterModel>>(
  CharacterViewModel.new,
);


// 4. Character ViewModel
class CharacterViewModel extends AsyncNotifier<List<CharacterModel>> {

  // Initial API Call
  @override
  Future<List<CharacterModel>> build() async {

    final repository = ref.watch(characterRepositoryProvider);

    final response = await repository.getCharacters();

    return response.results;
  }


  // Refresh Characters
  Future<void> refreshCharacters({String? name}) async {

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {

      final repository = ref.read(characterRepositoryProvider);

      final response = await repository.getCharacters(
        page: 1,
        name: name,
      );

      return response.results;
    });
  }
}
