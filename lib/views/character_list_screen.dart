import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../viewmodels/character_viewmodel.dart';
import '../models/character_model.dart';

class CharacterListScreen extends ConsumerWidget {
  const CharacterListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final charactersAsync = ref.watch(characterViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Character Explorer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: charactersAsync.when(

        // Loading State
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        // Error State
        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 55,
                    color: Colors.red,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(characterViewModelProvider.notifier)
                          .refreshCharacters();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },

        // Data State
        data: (characters) {

          if (characters.isEmpty) {
            return const Center(
              child: Text('No characters found'),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              return ref
                  .read(characterViewModelProvider.notifier)
                  .refreshCharacters();
            },

            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: characters.length,

              itemBuilder: (context, index) {
                final character = characters[index];

                return CharacterCard(
                  character: character,
                );
              },
            ),
          );
        },
      ),
    );
  }
}


// Character Card Widget

class CharacterCard extends StatelessWidget {
  final CharacterModel character;

  const CharacterCard({
    super.key,
    required this.character,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.all(10),

        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),

          child: CachedNetworkImage(
            imageUrl: character.image,
            width: 75,
            height: 75,
            fit: BoxFit.cover,

            placeholder: (context, url) {
              return const SizedBox(
                width: 75,
                height: 75,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            },

            errorWidget: (context, url, error) {
              return const SizedBox(
                width: 75,
                height: 75,
                child: Icon(Icons.person),
              );
            },
          ),
        ),

        title: Text(
          character.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status: ${character.status}'),
              Text('Species: ${character.species}'),
              Text('Gender: ${character.gender}'),
            ],
          ),
        ),
      ),
    );
  }
}
