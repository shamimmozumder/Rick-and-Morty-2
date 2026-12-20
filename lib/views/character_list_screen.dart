
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:go_router/go_router.dart';

import '../models/character_model.dart';
import '../viewmodels/character_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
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

  // Current Search Query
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

    // Observe Character Pagination State
    final pagingState = ref.watch(
      characterViewModelProvider,
    );

    // Access Character ViewModel
    final characterViewModel = ref.read(
      characterViewModelProvider.notifier,
    );

    // Observe Settings
    final settingsAsync = ref.watch(
      settingsViewModelProvider,
    );

    // Current View Mode
    final isGridView =
        settingsAsync.value?.isGridView ?? false;


    // Shared Pagination Builder
    final delegate = PagedChildBuilderDelegate<CharacterModel>(

      // Character Item
      itemBuilder: (context, character, index) {

        if (isGridView) {
          return CharacterGridCard(
            character: character,
          );
        }

        return CharacterCard(
          character: character,
        );
      },


      // First Page Loading
      firstPageProgressIndicatorBuilder: (context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },


      // Next Page Loading
      newPageProgressIndicatorBuilder: (context) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },


      // First Page Error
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
                  onPressed: characterViewModel.fetchNextPage,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },


      // Next Page Error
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
                onPressed: characterViewModel.fetchNextPage,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry loading more'),
              ),
            ],
          ),
        );
      },


      // Empty Search Result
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


      // End of Pagination
      noMoreItemsIndicatorBuilder: (context) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text('No more characters'),
          ),
        );
      },

      invisibleItemsThreshold: 3,
    );


    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Character Explorer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        actions: [

          // Favorites Screen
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

          // Settings Screen
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              context.push('/settings');
            },
          ),

          const SizedBox(width: 5),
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


          // Character List / Grid
          Expanded(
            child: RefreshIndicator(

              onRefresh: characterViewModel.refreshCharacters,

              child: isGridView

              // Grid Layout
                  ? PagedGridView<int, CharacterModel>(
                key: ValueKey(
                  'grid_$_activeSearchQuery',
                ),

                state: pagingState,

                fetchNextPage:
                characterViewModel.fetchNextPage,

                physics:
                const AlwaysScrollableScrollPhysics(),

                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.72,
                ),

                builderDelegate: delegate,
              )

              // List Layout
                  : PagedListView<int, CharacterModel>(
                key: ValueKey(
                  'list_$_activeSearchQuery',
                ),

                state: pagingState,

                fetchNextPage:
                characterViewModel.fetchNextPage,

                physics:
                const AlwaysScrollableScrollPhysics(),

                builderDelegate: delegate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// List View Character Card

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


// Grid View Character Card

class CharacterGridCard extends StatelessWidget {

  final CharacterModel character;

  const CharacterGridCard({
    super.key,
    required this.character,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(4),

      child: InkWell(

        onTap: () {
          context.push(
            '/character/${character.id}',
            extra: character,
          );
        },

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Character Image and Favorite Button
            Expanded(
              child: Stack(
                fit: StackFit.expand,

                children: [

                  CachedNetworkImage(
                    imageUrl: character.image,
                    fit: BoxFit.cover,

                    placeholder: (context, url) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    },

                    errorWidget: (context, url, error) {
                      return const Center(
                        child: Icon(
                          Icons.person,
                          size: 50,
                        ),
                      );
                    },
                  ),

                  Positioned(
                    top: 5,
                    right: 5,

                    child: Material(
                      elevation: 2,
                      color: Theme.of(context).colorScheme.surface,
                      shape: const CircleBorder(),

                      child: FavoriteButton(
                        character: character,
                      ),
                    ),
                  ),
                ],
              ),
            ),


            // Character Information
            Padding(
              padding: const EdgeInsets.all(10),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(
                    character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    character.status,
                    style: TextStyle(
                      color: character.status.toLowerCase() == 'alive'
                          ? Colors.green
                          : character.status.toLowerCase() == 'dead'
                          ? Colors.red
                          : Colors.orange,
                      fontSize: 12,
                    ),
                  ),

                  Text(
                    character.species,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
