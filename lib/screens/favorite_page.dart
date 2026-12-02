import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/game_card.dart';
import '../components/state_views.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'game_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: Obx(() {
        if (c.favorites.isEmpty) {
          return const EmptyView(
            icon: Icons.favorite_border,
            message: 'Você ainda não favoritou nenhum jogo.',
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: c.favorites.length,
                itemBuilder: (context, index) {
                  final game = c.favorites[index];
                  return GameCard(
                    game: game,
                    onTap: () => openGameDetail(game),
                    trailing: TextButton(
                      onPressed: () => c.toggleFavorite(game),
                      child: const Text('Remover',
                          style: TextStyle(color: AppTheme.red)),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                c.favorites.length == 1
                    ? '1 jogo favorito'
                    : '${c.favorites.length} jogos favoritos',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ],
        );
      }),
    );
  }
}