import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/character_model.dart';
import '../repositories/favorites_repository.dart';
import '../services/database_service.dart';


// 1. Database Service Provider
final databaseServiceProvider =
Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});


// 2. Favorites Repository Provider
final favoritesRepositoryProvider =
Provider<FavoritesRepository>((ref) {

  final databaseService = ref.watch(databaseServiceProvider);

  return FavoritesRepository(
    databaseService: databaseService,
  );
});


// 3. Favorites ViewModel Provider
final favoritesViewModelProvider =
AsyncNotifierProvider<FavoritesViewModel, List<CharacterModel>>(
  FavoritesViewModel.new,
);


// 4. Favorites ViewModel
class FavoritesViewModel
    extends AsyncNotifier<List<CharacterModel>> {

  // Initial load of favorite characters
  @override
  Future<List<CharacterModel>> build() async {

    final repository = ref.watch(favoritesRepositoryProvider);

    return repository.getFavorites();
  }


  // 5. Add or Remove Favorite
  Future<void> toggleFavorite(
      CharacterModel character,
      ) async {

    final repository = ref.read(favoritesRepositoryProvider);

    state = await AsyncValue.guard(() async {

      // Check whether character is already favorite
      final alreadyFavorite = await repository.isFavorite(
        character.id,
      );

      if (alreadyFavorite) {

        // Remove favorite from database
        await repository.removeFavorite(character.id);

      } else {

        // Add favorite to database
        await repository.addFavorite(character);
      }

      // Get updated favorite list
      return repository.getFavorites();
    });
  }


  // 6. Refresh Favorites
  Future<void> refreshFavorites() async {

    final repository = ref.read(favoritesRepositoryProvider);

    // Show loading state
    state = const AsyncLoading();

    // Load updated favorite list
    state = await AsyncValue.guard(
          () => repository.getFavorites(),
    );
  }


  // 7. Check Favorite Status
  Future<bool> isFavorite(int id) async {

    final repository = ref.read(favoritesRepositoryProvider);

    return repository.isFavorite(id);
  }
}
