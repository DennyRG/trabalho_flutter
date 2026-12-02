import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/game_card.dart';
import '../components/source_link.dart';
import '../components/state_views.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'favorite_page.dart';
import 'filter_page.dart';
import 'game_detail_page.dart';

class GameListPage extends StatefulWidget {
  const GameListPage({super.key});

  @override
  State<GameListPage> createState() => _GameListPageState();
}

class _GameListPageState extends State<GameListPage> {
  final GameController c = Get.find<GameController>();
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.sports_esports, color: AppTheme.red),
            SizedBox(width: 8),
            Text('GAME HUB',
                style:
                TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () => c.loadGames(),
          ),
          Obx(() => IconButton(
            tooltip: 'Filtros',
            icon: Badge(
              isLabelVisible: c.filtersActive.value,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
            onPressed: () {
              c.prepareDraft();
              Get.to(() => const FilterPage());
            },
          )),
          Obx(() => IconButton(
            tooltip: 'Favoritos',
            icon: Badge(
              isLabelVisible: c.favorites.isNotEmpty,
              label: Text('${c.favorites.length}'),
              child: const Icon(Icons.favorite),
            ),
            onPressed: () => Get.to(() => const FavoritePage()),
          )),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (value) {
                c.searchQuery.value = value;
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Buscar jogo...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchCtrl.clear();
                    c.searchQuery.value = '';
                    setState(() {});
                  },
                ),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.errorMessage.value != null) {
                return ErrorView(
                  message: c.errorMessage.value!,
                  onRetry: () => c.loadGames(),
                );
              }
              if (c.games.isEmpty) {
                return const EmptyView(
                  icon: Icons.videogame_asset_off,
                  message: 'Nenhum jogo disponível para esta seleção.',
                );
              }

              final list = c.filteredGames;
              if (list.isEmpty) {
                return EmptyView(
                  icon: Icons.search_off,
                  message:
                  'Nenhum jogo encontrado para "${c.searchQuery.value}".',
                );
              }

              return RefreshIndicator(
                color: AppTheme.red,
                onRefresh: () => c.loadGames(silent: true),
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 380,
                    mainAxisExtent: 290,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final game = list[index];
                    return GameCard(
                      game: game,
                      onTap: () => openGameDetail(game),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: const SourceLink(),
    );
  }
}