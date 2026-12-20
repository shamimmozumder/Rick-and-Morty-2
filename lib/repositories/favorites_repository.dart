import '../models/character_model.dart';
import '../services/database_service.dart';

class FavoritesRepository {

  // Database Service reference
  final DatabaseService _databaseService;

  // Constructor
  FavoritesRepository({
    required DatabaseService databaseService,
  }) : _databaseService = databaseService;

  // Get all favorite characters
  Future<List<CharacterModel>> getFavorites() {
    return _databaseService.getFavorites();
  }

  // Add a character to favorites
  Future<void> addFavorite(
      CharacterModel character,
      ) {
    return _databaseService.insertFavorite(character);
  }

  // Remove a character from favorites
  Future<void> removeFavorite(int id) {
    return _databaseService.deleteFavorite(id);
  }

  // Check whether a character is favorite
  Future<bool> isFavorite(int id) {
    return _databaseService.isFavorite(id);
  }
}
