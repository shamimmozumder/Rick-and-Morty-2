import 'dart:convert';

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


  // 1. Convert API JSON to CharacterModel
  factory CharacterModel.fromJson(
      Map<String, dynamic> json,
      ) {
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


  // 2. Convert CharacterModel to Database Map
  Map<String, Object?> toDatabaseMap() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,

      'origin_name': origin.name,
      'origin_url': origin.url,

      'location_name': location.name,
      'location_url': location.url,

      'image': image,
      'episode': jsonEncode(episode),
      'url': url,
      'created': created,
    };
  }


  // 3. Convert Database Map to CharacterModel
  factory CharacterModel.fromDatabaseMap(
      Map<String, Object?> map,
      ) {
    return CharacterModel(
      id: map['id'] as int,
      name: map['name'] as String,
      status: map['status'] as String,
      species: map['species'] as String,
      type: map['type'] as String,
      gender: map['gender'] as String,

      origin: CharacterLocationInfo(
        name: map['origin_name'] as String,
        url: map['origin_url'] as String,
      ),

      location: CharacterLocationInfo(
        name: map['location_name'] as String,
        url: map['location_url'] as String,
      ),

      image: map['image'] as String,

      episode: (jsonDecode(map['episode'] as String)
      as List<dynamic>)
          .map((item) => item.toString())
          .toList(),

      url: map['url'] as String,
      created: map['created'] as String,
    );
  }
}


// Character Origin and Location Model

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
