import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/state_views.dart';
import '../controllers/game_controller.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';
import '../utils/link_helper.dart';

void openGameDetail(GameModel game) {
  Get.find<GameController>().loadDetail(game.id);
  Get.to(() => GameDetailPage(game: game));
}

class GameDetailPage extends StatelessWidget {
  final GameModel game;

  const GameDetailPage({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes')),
      body: Obx(() {
        if (c.isLoadingDetail.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.detailError.value != null) {
          return ErrorView(
            message: c.detailError.value!,
            onRetry: () => c.loadDetail(game.id),
          );
        }
        final d = c.detail.value;
        if (d == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return _DetailContent(detail: d, game: game, controller: c);
      }),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final GameDetailModel detail;
  final GameModel game;
  final GameController controller;

  const _DetailContent({
    required this.detail,
    required this.game,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final req = detail.minimumSystemRequirements;
    final mainImage =
    detail.screenshots.isNotEmpty ? detail.screenshots.first : detail.thumbnail;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    mainImage,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppTheme.surfaceLight,
                      child: const Center(
                        child: Icon(Icons.image_not_supported_outlined,
                            size: 48, color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(detail.title,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _chip(detail.genre),
                  _chip(detail.platform),
                  if (detail.status.isNotEmpty) _chip(detail.status),
                ],
              ),
              const SizedBox(height: 20),
              _sectionTitle('Sobre o jogo'),
              Text(
                detail.description.isEmpty
                    ? 'Descrição não informada.'
                    : detail.description,
                style: const TextStyle(height: 1.5),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Informações'),
              _infoRow('Gênero', detail.genre),
              _infoRow('Plataforma', detail.platform),
              _infoRow('Desenvolvedora', detail.developer),
              _infoRow('Publicadora', detail.publisher),
              _infoRow('Lançamento', detail.formattedReleaseDate),
              const SizedBox(height: 20),
              _sectionTitle('Requisitos mínimos'),
              if (req == null || req.isEmpty)
                const Text('Requisitos não informados para este jogo.',
                    style: TextStyle(color: AppTheme.textSecondary))
              else ...[
                if (req.os != null) _infoRow('Sistema', req.os!),
                if (req.processor != null)
                  _infoRow('Processador', req.processor!),
                if (req.memory != null) _infoRow('Memória', req.memory!),
                if (req.graphics != null)
                  _infoRow('Placa de vídeo', req.graphics!),
                if (req.storage != null)
                  _infoRow('Armazenamento', req.storage!),
              ],
              const SizedBox(height: 20),
              if (detail.screenshots.isNotEmpty) ...[
                _sectionTitle('Screenshots'),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: detail.screenshots.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          detail.screenshots[i],
                          width: 250,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.high,
                          webHtmlElementStrategy:
                          WebHtmlElementStrategy.prefer,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 250,
                                color: AppTheme.surfaceLight,
                                child: const Icon(
                                    Icons.image_not_supported_outlined,
                                    color: AppTheme.textSecondary),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => openLink(detail.gameUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Acessar jogo'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: Obx(() {
                  final fav = controller.isFavorite(game.id);
                  return OutlinedButton.icon(
                    onPressed: () => controller.toggleFavorite(game),
                    icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                        color: AppTheme.red),
                    label: Text(fav ? 'Remover dos favoritos' : 'Favoritar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppTheme.red),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text) => Chip(
    label: Text(text),
    backgroundColor: AppTheme.surfaceLight,
    side: BorderSide.none,
  );

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.red)),
  );

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text('$label:',
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        Expanded(child: Text(value.isEmpty ? 'Não informado' : value)),
      ],
    ),
  );
}