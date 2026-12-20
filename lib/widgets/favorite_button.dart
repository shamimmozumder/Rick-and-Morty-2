import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/character_model.dart';
import '../viewmodels/favorites_viewmodel.dart';

class FavoriteButton extends ConsumerWidget {

  final CharacterModel character;

  const FavoriteButton({
    super.key,
    required this.character,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Observe favorite list
    final favoritesAsync = ref.watch(
      favoritesViewModelProvider,
    );

    // Check whether current character is favorite
    final isFavorite = favoritesAsync.when(
      data: (favorites) {
        return favorites.any(
              (item) => item.id == character.id,
        );
      },
      loading: () => false,
      error: (error, stackTrace) => false,
    );

    return IconButton(
      tooltip: isFavorite
          ? 'Remove from favorites'
          : 'Add to favorites',

      icon: Icon(
        isFavorite
            ? Icons.favorite
            : Icons.favorite_border,

        color: isFavorite ? Colors.red : null,
      ),

      onPressed: () {
        ref
            .read(favoritesViewModelProvider.notifier)
            .toggleFavorite(character);
      },
    );
  }
}
