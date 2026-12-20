import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/settings_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Observe settings
    final settingsAsync = ref.watch(settingsViewModelProvider);

    return Scaffold(

      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),

      body: settingsAsync.when(

        // Loading settings
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        // Settings error
        error: (error, stackTrace) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Text(error.toString()),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(settingsViewModelProvider);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        },

        // Settings loaded
        data: (settings) {

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [

              // Appearance Section
              const Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      const Row(
                        children: [
                          Icon(Icons.palette_outlined),

                          SizedBox(width: 10),

                          Text(
                            'Theme Mode',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Choose your preferred app appearance.',
                      ),

                      const SizedBox(height: 16),

                      // Theme Selection
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,

                        children: [

                          ChoiceChip(
                            avatar: const Icon(
                              Icons.settings_suggest,
                              size: 18,
                            ),

                            label: const Text('System'),

                            selected: settings.themeMode ==
                                ThemeMode.system,

                            onSelected: (selected) async {
                              if (!selected) return;

                              try {
                                await ref
                                    .read(settingsViewModelProvider.notifier)
                                    .updateThemeMode(ThemeMode.system);
                              } catch (error) {
                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Could not save theme: $error',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),

                          ChoiceChip(
                            avatar: const Icon(
                              Icons.light_mode,
                              size: 18,
                            ),

                            label: const Text('Light'),

                            selected: settings.themeMode ==
                                ThemeMode.light,

                            onSelected: (selected) async {
                              if (!selected) return;

                              try {
                                await ref
                                    .read(settingsViewModelProvider.notifier)
                                    .updateThemeMode(ThemeMode.light);
                              } catch (error) {
                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Could not save theme: $error',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),

                          ChoiceChip(
                            avatar: const Icon(
                              Icons.dark_mode,
                              size: 18,
                            ),

                            label: const Text('Dark'),

                            selected: settings.themeMode ==
                                ThemeMode.dark,

                            onSelected: (selected) async {
                              if (!selected) return;

                              try {
                                await ref
                                    .read(settingsViewModelProvider.notifier)
                                    .updateThemeMode(ThemeMode.dark);
                              } catch (error) {
                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Could not save theme: $error',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Display Section
              const Text(
                'Display',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: SwitchListTile(
                  secondary: Icon(
                    settings.isGridView
                        ? Icons.grid_view
                        : Icons.view_list,
                  ),

                  title: const Text(
                    'Grid View',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    settings.isGridView
                        ? 'Characters are displayed in a grid.'
                        : 'Characters are displayed in a list.',
                  ),

                  value: settings.isGridView,

                  onChanged: (value) async {

                    try {
                      await ref
                          .read(settingsViewModelProvider.notifier)
                          .updateGridView(value);
                    } catch (error) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        SnackBar(
                          content: Text(
                            'Could not save view preference: $error',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Information
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),

                  title: const Text('Character Explorer'),

                  subtitle: const Text(
                    'Settings are saved automatically on this device.',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
