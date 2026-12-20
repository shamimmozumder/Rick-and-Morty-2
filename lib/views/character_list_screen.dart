import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../models/character_model.dart';
import '../viewmodels/character_viewmodel.dart';


class CharacterListScreen extends ConsumerWidget {
  const CharacterListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Watch Pagination State
    final pagingState = ref.watch(characterViewModelProvider);

    // Get ViewModel
    final viewModel = ref.read(characterViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Character Explorer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: RefreshIndicator(
        onRefresh: viewModel.refreshCharacters,

        child: PagedListView<int, CharacterModel>(
          state: pagingState,

          // Request next page automatically
          fetchNextPage: viewModel.fetchNextPage,

          physics: const AlwaysScrollableScrollPhysics(),

          builderDelegate: PagedChildBuilderDelegate<CharacterModel>(

            // Character item
            itemBuilder: (context, character, index) {
              return CharacterCard(character: character);
            },

            // First page loading
            firstPageProgressIndicatorBuilder: (context) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            },

            // Next page loading
            newPageProgressIndicatorBuilder: (context) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            },

            // First page error
            firstPageErrorIndicatorBuilder: (context, error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Failed to load characters'),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: viewModel.fetchNextPage,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            },

            // Next page error
            newPageErrorIndicatorBuilder: (context, error) {
              return Center(
                child: TextButton(
                  onPressed: viewModel.fetchNextPage,
                  child: const Text('Retry loading more'),
                ),
              );
            },

            // Empty result
            noItemsFoundIndicatorBuilder: (context) {
              return const Center(
                child: Text('No characters found'),
              );
            },

            // End of list
            noMoreItemsIndicatorBuilder: (context) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text('No more characters'),
                ),
              );
            },

            // Load next page before reaching the absolute end
            invisibleItemsThreshold: 3,
          ),
        ),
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
