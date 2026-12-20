
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:go_router/go_router.dart';

import '../models/character_model.dart';
import '../viewmodels/character_viewmodel.dart';
import '../widgets/favorite_button.dart';

class CharacterListScreen extends ConsumerStatefulWidget {
  const CharacterListScreen({super.key});

  @override
  ConsumerState<CharacterListScreen> createState() {
    return _CharacterListScreenState();
  }
}

class _CharacterListScreenState
    extends ConsumerState<CharacterListScreen> {

  // Search Text Controller
  final TextEditingController _searchController =
  TextEditingController();

  // Debounce Timer
  Timer? _debounce;

  // Current displayed search query
  String _activeSearchQuery = '';

  // Search Text Changed
  void _onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 500),
          () {
        if (!mounted) return;

        final query = value.trim();

        setState(() {
          _activeSearchQuery = query;
        });

        // Call Riverpod ViewModel
        ref
            .read(characterViewModelProvider.notifier)
            .searchCharacters(query);
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Observe Pagination State
    final pagingState = ref.watch(characterViewModelProvider);

    // Access ViewModel
    final viewModel =
    ref.read(characterViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Character Explorer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        // Navigate to Favorites Screen
        actions: [
          IconButton(
            tooltip: 'My Favorites',
            icon: const Icon(
              Icons.favorite,
              color: Colors.red,
            ),
            onPressed: () {
              context.push('/favorites');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [

          // Search Box
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,

              decoration: InputDecoration(
                hintText: 'Search characters by name',

                prefixIcon: const Icon(Icons.search),

                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
              ),
            ),
          ),

          // Character List
          Expanded(
            child: RefreshIndicator(
              onRefresh: viewModel.refreshCharacters,

              child: PagedListView<int, CharacterModel>(
                key: ValueKey(_activeSearchQuery),

                state: pagingState,

                fetchNextPage: viewModel.fetchNextPage,

                physics: const AlwaysScrollableScrollPhysics(),

                builderDelegate:
                PagedChildBuilderDelegate<CharacterModel>(

                  // Character Card
                  itemBuilder: (context, character, index) {
                    return CharacterCard(
                      character: character,
                    );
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
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 55,
                            ),

                            const SizedBox(height: 16),

                            const Text(
                              'Failed to load characters',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            SelectableText(
                              error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 20),

                            ElevatedButton.icon(
                              onPressed: viewModel.fetchNextPage,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },

                  // Next page error
                  newPageErrorIndicatorBuilder: (context, error) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [

                          SelectableText(
                            error.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),

                          TextButton.icon(
                            onPressed: viewModel.fetchNextPage,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry loading more'),
                          ),
                        ],
                      ),
                    );
                  },

                  // No search result
                  noItemsFoundIndicatorBuilder: (context) {
                    final message = _activeSearchQuery.isEmpty
                        ? 'No characters found'
                        : 'No characters found for "$_activeSearchQuery"';

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },

                  // End of pagination
                  noMoreItemsIndicatorBuilder: (context) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('No more characters'),
                      ),
                    );
                  },

                  invisibleItemsThreshold: 3,
                ),
              ),
            ),
          ),
        ],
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

        // Navigate to Character Details Screen
        onTap: () {
          context.push(
            '/character/${character.id}',
            extra: character,
          );
        },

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

        // Favorite Heart Button
        trailing: FavoriteButton(
          character: character,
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
