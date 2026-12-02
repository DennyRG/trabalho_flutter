import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/game_model.dart';
import '../models/game_detail_model.dart';
import '../services/game_service.dart';
import '../theme/app_theme.dart';

class GameController extends GetxController {
  final GameService _service = Get.find<GameService>();

  final games = <GameModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final searchQuery = ''.obs;

  final platform = 'all'.obs;
  final category = 'all'.obs;
  final sortBy = 'popularity'.obs;
  final filtersActive = false.obs;

  final draftPlatform = 'all'.obs;
  final draftCategory = 'all'.obs;
  final draftSortBy = 'popularity'.obs;


  final detail = Rxn<GameDetailModel>();
  final isLoadingDetail = false.obs;
  final detailError = RxnString();


  final favorites = <GameModel>[].obs;


  int _listRequestId = 0;
  int _detailRequestId = 0;

  @override
  void onReady() {
    super.onReady();
    loadGames(); // al abrir la app: GET /games
  }

  List<GameModel> get filteredGames {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return games.toList();
    return games.where((g) => g.title.toLowerCase().contains(q)).toList();
  }


  Future<void> loadGames({bool silent = false}) async {
    final requestId = ++_listRequestId;
    if (!silent) isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _service.fetchGames(
        // "Todas" => no se envía el parámetro
        platform: platform.value == 'all' ? null : platform.value,
        category: category.value == 'all' ? null : category.value,
        sortBy: filtersActive.value ? sortBy.value : null,
      );
      if (requestId != _listRequestId) return;
      games.assignAll(result);
    } on ApiException catch (e) {
      if (requestId != _listRequestId) return;
      errorMessage.value = e.message;
    } catch (_) {
      if (requestId != _listRequestId) return;
      errorMessage.value = 'Ocorreu um erro inesperado. Tente novamente.';
    } finally {
      if (requestId == _listRequestId) isLoading.value = false;
    }
  }

  void prepareDraft() {
    draftPlatform.value = platform.value;
    draftCategory.value = category.value;
    draftSortBy.value = sortBy.value;
  }

  void applyFilters() {
    platform.value = draftPlatform.value;
    category.value = draftCategory.value;
    sortBy.value = draftSortBy.value;
    filtersActive.value = true;
    loadGames();
  }

  void clearFilters() {
    platform.value = 'all';
    category.value = 'all';
    sortBy.value = 'popularity';
    draftPlatform.value = 'all';
    draftCategory.value = 'all';
    draftSortBy.value = 'popularity';
    filtersActive.value = false;
    searchQuery.value = '';
    loadGames();
  }

  Future<void> loadDetail(int id) async {
    final requestId = ++_detailRequestId;
    detail.value = null; // evita mostrar el juego anterior
    detailError.value = null;
    isLoadingDetail.value = true;

    try {
      final result = await _service.fetchGameDetail(id);
      if (requestId != _detailRequestId) return;
      detail.value = result;
    } on ApiException catch (e) {
      if (requestId != _detailRequestId) return;
      detailError.value = e.message;
    } catch (_) {
      if (requestId != _detailRequestId) return;
      detailError.value = 'Ocorreu um erro inesperado. Tente novamente.';
    } finally {
      if (requestId == _detailRequestId) isLoadingDetail.value = false;
    }
  }

  bool isFavorite(int id) => favorites.any((g) => g.id == id);

  void toggleFavorite(GameModel game) {
    final index = favorites.indexWhere((g) => g.id == game.id);
    if (index >= 0) {
      favorites.removeAt(index);
      _showMessage('Removido dos favoritos', '${game.title} foi removido.');
    } else {
      favorites.add(game);
      _showMessage('Adicionado aos favoritos', '${game.title} foi adicionado.');
    }
  }

  void _showMessage(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.surfaceLight,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }
}