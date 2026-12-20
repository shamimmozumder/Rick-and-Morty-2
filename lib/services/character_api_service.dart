
import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/character_page_model.dart';

class CharacterApiService {

  // 1. Dio object and configuration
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

  // 2. Get characters from API
  Future<CharacterPageModel> getCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {

    // Remove unnecessary spaces
    final searchName = name?.trim();
    final searchStatus = status?.trim().toLowerCase();

    try {

      // 3. Send GET request
      final response = await _dio.get(
        ApiConstants.characterEndpoint,

        queryParameters: {
          'page': page,

          if (searchName != null && searchName.isNotEmpty)
            'name': searchName,

          if (searchStatus != null && searchStatus.isNotEmpty)
            'status': searchStatus,
        },
      );

      // 4. Validate API response
      if (response.data is! Map) {
        throw const FormatException(
          'Invalid API response format.',
        );
      }

      final Map<String, dynamic> json =
      Map<String, dynamic>.from(response.data as Map);

      // 5. Convert JSON to CharacterPageModel
      return CharacterPageModel.fromJson(json);

    } on DioException catch (error) {

      final statusCode = error.response?.statusCode;

      // 6. Handle empty search or filter results
      if (statusCode == 404 &&
          ((searchName != null && searchName.isNotEmpty) ||
              (searchStatus != null && searchStatus.isNotEmpty))) {

        return CharacterPageModel(
          info: PaginationInfo(
            count: 0,
            pages: 0,
            next: null,
            prev: null,
          ),
          results: const [],
        );
      }

      // 7. Handle other 404 errors
      if (statusCode == 404) {
        throw Exception(
          'Requested character page was not found.',
        );
      }

      // 8. Handle timeout errors
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {

        throw Exception(
          'Request timed out. Please try again.',
        );
      }

      // 9. Handle connection errors
      if (error.type == DioExceptionType.connectionError) {

        throw Exception(
          'Could not connect to the API server. '
              'Please check your internet connection. '
              'Details: ${error.error ?? error.message}',
        );
      }

      // 10. Handle SSL certificate error
      if (error.type == DioExceptionType.badCertificate) {

        throw Exception(
          'Secure connection failed. '
              'Please check your network or certificate settings.',
        );
      }

      // 11. Handle other API errors
      throw Exception(
        'Failed to load characters. '
            'Status: $statusCode, '
            'Message: ${error.message}',
      );
    }
  }
}
