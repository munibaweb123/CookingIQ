import os

files = {
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\pantry_input\pantry_input_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/pantry_provider.dart';

class PantryInputScreen extends ConsumerWidget {
  const PantryInputScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: const Text('Pantry Input'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.kitchen, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'Add ingredients here',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
''',
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\cooking_mode\cooking_mode_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

class CookingModeScreen extends ConsumerWidget {
  const CookingModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: const Text('Cooking Mode'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'Cooking in progress...',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
''',
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\search\search_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: Text(AppStrings.get('nav_search', 'roman_urdu')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'Search for recipes here',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
''',
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\cookbook\cookbook_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class CookbookScreen extends ConsumerWidget {
  const CookbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: Text(AppStrings.get('nav_cookbook', 'roman_urdu')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.book, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'Your saved recipes',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
''',
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\history\history_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: Text(AppStrings.get('nav_history', 'roman_urdu')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'Your cooking history',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
''',
    r'c:\projects\PakCook-AI\pakcook_ai\lib\ui\screens\settings\settings_screen.dart': '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: Text(AppStrings.get('nav_settings', 'roman_urdu')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, size: 64, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            const Text(
              'App settings',
              style: TextStyle(color: AppColors.textLight, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
'''
}

for path, content in files.items():
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Wrote {path}")
