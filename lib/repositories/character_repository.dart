import '../models/character_page_model.dart';
import '../services/character_api_service.dart';

class CharacterRepository {

  // API Service object
  final CharacterApiService _apiService;

  // Constructor
  CharacterRepository({
    required CharacterApiService apiService,
  }) : _apiService = apiService;

  // Get characters from repository
  Future<CharacterPageModel> getCharacters({
    int page = 1,
    String? name,
  }) {
    return _apiService.getCharacters(
      page: page,
      name: name,
    );
  }
}
