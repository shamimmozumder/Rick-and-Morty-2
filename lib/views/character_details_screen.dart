import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/character_model.dart';
import '../widgets/favorite_button.dart';

class CharacterDetailsScreen extends StatelessWidget {

  final CharacterModel character;

  const CharacterDetailsScreen({
    super.key,
    required this.character,
  });


  // Status color
  Color getStatusColor() {

    switch (character.status.toLowerCase()) {

      case 'alive':
        return Colors.green;

      case 'dead':
        return Colors.red;

      default:
        return Colors.orange;
    }
  }


  @override
  Widget build(BuildContext context) {

    // Convert created date
    final createdDate = DateTime.tryParse(
      character.created,
    );

    final formattedDate = createdDate == null
        ? 'Unknown'
        : '${createdDate.day}/${createdDate.month}/${createdDate.year}';

    return Scaffold(

      appBar: AppBar(
        title: Text(character.name),
        centerTitle: true,

        // Favorite Button
        actions: [
          FavoriteButton(
            character: character,
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: ListView(
        children: [

          // Character Image
          CachedNetworkImage(
            imageUrl: character.image,
            height: 280,
            width: double.infinity,
            fit: BoxFit.cover,

            placeholder: (context, url) {
              return const SizedBox(
                height: 280,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            },

            errorWidget: (context, url, error) {
              return const SizedBox(
                height: 280,
                child: Icon(
                  Icons.person,
                  size: 100,
                ),
              );
            },
          ),

          // Character Information
          Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // Character Name
                Text(
                  character.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Character Status
                Row(
                  children: [

                    Container(
                      height: 12,
                      width: 12,

                      decoration: BoxDecoration(
                        color: getStatusColor(),
                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      '${character.status} - ${character.species}',
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Character Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                _InfoCard(
                  icon: Icons.person,
                  title: 'Gender',
                  value: character.gender,
                ),

                _InfoCard(
                  icon: Icons.category,
                  title: 'Type',
                  value: character.type.isEmpty
                      ? 'Not specified'
                      : character.type,
                ),

                _InfoCard(
                  icon: Icons.public,
                  title: 'Origin',
                  value: character.origin.name,
                ),

                _InfoCard(
                  icon: Icons.location_on,
                  title: 'Last Known Location',
                  value: character.location.name,
                ),

                _InfoCard(
                  icon: Icons.movie,
                  title: 'Episodes',
                  value: '${character.episode.length} episodes',
                ),

                _InfoCard(
                  icon: Icons.calendar_today,
                  title: 'Created Date',
                  value: formattedDate,
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// Reusable Information Card

class _InfoCard extends StatelessWidget {

  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      margin: const EdgeInsets.only(bottom: 10),

      child: ListTile(

        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(value),
      ),
    );
  }
}
