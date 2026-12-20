import 'character_model.dart';

class CharacterPageModel {
  final PaginationInfo info;
  final List<CharacterModel> results;

  CharacterPageModel({
    required this.info,
    required this.results,
  });

  factory CharacterPageModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final infoJson =
        json['info'] as Map<String, dynamic>? ?? {};

    final resultsJson =
        json['results'] as List<dynamic>? ?? [];

    return CharacterPageModel(
      info: PaginationInfo.fromJson(infoJson),

      results: resultsJson.map((item) {
        return CharacterModel.fromJson(
          item as Map<String, dynamic>,
        );
      }).toList(),
    );
  }
}


// Pagination Information Model

class PaginationInfo {
  final int count;
  final int pages;
  final String? next;
  final String? prev;

  PaginationInfo({
    required this.count,
    required this.pages,
    required this.next,
    required this.prev,
  });

  factory PaginationInfo.fromJson(
      Map<String, dynamic> json,
      ) {
    return PaginationInfo(
      count: json['count'] as int? ?? 0,
      pages: json['pages'] as int? ?? 0,
      next: json['next'] as String?,
      prev: json['prev'] as String?,
    );
  }
}
