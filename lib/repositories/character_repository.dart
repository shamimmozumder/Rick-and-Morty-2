import '../models/character_page_model.dart';
import '../services/character_api_service.dart';

class CharacterRepository {
  final CharacterApiService _apiService;

  CharacterRepository({
    required CharacterApiService apiService,
  }) : _apiService = apiService;

  Future<CharacterPageModel> getCharacters({
    int page = 1,
    String? name,
    String? status,
  }) {
    return _apiService.getCharacters(
      page: page,
      name: name,
      status: status,
    );
  }
}
