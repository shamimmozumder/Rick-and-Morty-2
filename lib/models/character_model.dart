class CharacterModel {
  final int id;
  final String name;
  final String status;
  final String species;
  final String type;
  final String gender;
  final CharacterLocationInfo origin;
  final CharacterLocationInfo location;
  final String image;
  final List<String> episode;
  final String url;
  final String created;

  CharacterModel({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.image,
    required this.episode,
    required this.url,
    required this.created,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    final originJson =
        json['origin'] as Map<String, dynamic>? ?? {};

    final locationJson =
        json['location'] as Map<String, dynamic>? ?? {};

    return CharacterModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown',
      status: json['status'] as String? ?? 'unknown',
      species: json['species'] as String? ?? 'Unknown',
      type: json['type'] as String? ?? '',
      gender: json['gender'] as String? ?? 'unknown',

      origin: CharacterLocationInfo.fromJson(originJson),
      location: CharacterLocationInfo.fromJson(locationJson),

      image: json['image'] as String? ?? '',
      episode: (json['episode'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),

      url: json['url'] as String? ?? '',
      created: json['created'] as String? ?? '',
    );
  }
}


// Character-এর Origin এবং Last Known Location-এর Model

class CharacterLocationInfo {
  final String name;
  final String url;

  CharacterLocationInfo({
    required this.name,
    required this.url,
  });

  factory CharacterLocationInfo.fromJson(
      Map<String, dynamic> json,
      ) {
    return CharacterLocationInfo(
      name: json['name'] as String? ?? 'Unknown',
      url: json['url'] as String? ?? '',
    );
  }
}
