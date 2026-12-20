import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/character_page_model.dart';

class CharacterApiService {

  // Dio object
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  // Get characters from API
  Future<CharacterPageModel> getCharacters({
    int page = 1,
    String? name,
  }) async {

    try {
      final response = await _dio.get(
        ApiConstants.characterEndpoint,

        queryParameters: {
          'page': page,

          if (name != null && name.trim().isNotEmpty)
            'name': name.trim(),
        },
      );

      // Convert API JSON to Map
      final Map<String, dynamic> json =
      Map<String, dynamic>.from(response.data as Map);

      // Convert JSON Map to CharacterPageModel
      return CharacterPageModel.fromJson(json);

    } on DioException catch (error) {

      // No characters found
      if (error.response?.statusCode == 404) {
        throw Exception('No characters found.');
      }

      // Timeout error
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw Exception('Request timed out. Please try again.');
      }

      // Internet connection error
      if (error.type == DioExceptionType.connectionError) {
        throw Exception(
          'No internet connection. Please check your network.',
        );
      }

      // Other API errors
      throw Exception(
        'Failed to load characters: ${error.message}',
      );
    }
  }
}
