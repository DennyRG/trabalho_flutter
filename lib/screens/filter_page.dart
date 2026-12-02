import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';

class FilterPage extends StatelessWidget {
  const FilterPage({super.key});

  static const Map<String, String> platforms = {
    'all': 'Todas',
    'windows': 'Windows',
    'browser': 'Navegador',
  };

  static const Map<String, String> categories = {
    'all': 'Todas',
    'shooter': 'Shooter',
    'mmorpg': 'MMORPG',
    'strategy': 'Strategy',
    'racing': 'Racing',
  };

  static const Map<String, String> sorts = {
    'popularity': 'Popularidade',
    'alphabetical': 'Ordem alfabética',
    'release-date': 'Lançamento',
  };

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Filtros')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Plataforma', platforms, c.draftPlatform),
          const SizedBox(height: 24),
          _section('Categoria', categories, c.draftCategory),
          const SizedBox(height: 24),
          _section('Ordenação', sorts, c.draftSortBy),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              c.applyFilters();
              Get.back();
            },
            child: const Text('Aplicar filtros'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              c.clearFilters();
              Get.back();
            },
            child: const Text('Limpar filtros',
                style: TextStyle(color: AppTheme.red)),
          ),
        ],
      ),
    );
  }

  Widget _section(
      String title, Map<String, String> options, RxString selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Obx(() => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.entries.map((entry) {
            final isSelected = selected.value == entry.key;
            return ChoiceChip(
              label: Text(entry.value),
              selected: isSelected,
              selectedColor: AppTheme.red,
              backgroundColor: AppTheme.surfaceLight,
              checkmarkColor: Colors.white,
              labelStyle: const TextStyle(color: Colors.white),
              side: BorderSide.none,
              onSelected: (_) => selected.value = entry.key,
            );
          }).toList(),
        )),
      ],
    );
  }
}