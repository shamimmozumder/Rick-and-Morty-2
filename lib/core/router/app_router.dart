
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/character_model.dart';

import '../../views/character_list_screen.dart';
import '../../views/character_details_screen.dart';
import '../../views/favorites_screen.dart';
import '../../views/settings_screen.dart';

final GoRouter appRouter = GoRouter(

  initialLocation: '/',

  routes: [

    // Character List Screen
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const CharacterListScreen();
      },
    ),

    // Character Details Screen
    GoRoute(
      path: '/character/:id',
      builder: (context, state) {

        final character = state.extra;

        if (character is CharacterModel) {
          return CharacterDetailsScreen(
            character: character,
          );
        }

        return const Scaffold(
          body: Center(
            child: Text('Character data unavailable'),
          ),
        );
      },
    ),

    // Favorites Screen
    GoRoute(
      path: '/favorites',
      builder: (context, state) {
        return const FavoritesScreen();
      },
    ),

    // Settings Screen
    GoRoute(
      path: '/settings',
      builder: (context, state) {
        return const SettingsScreen();
      },
    ),
  ],
);
