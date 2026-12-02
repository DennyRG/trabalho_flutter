import 'dart:convert';
import 'package:get/get.dart';
import '../models/game_model.dart';
import '../models/game_detail_model.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class GameService extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = 'https://www.freetogame.com/api';
    httpClient.timeout = const Duration(seconds: 15);
    super.onInit();
  }


  Future<List<GameModel>> fetchGames({
    String? platform,
    String? category,
    String? sortBy,
  }) async {
    final query = <String, String>{};
    if (platform != null) query['platform'] = platform;
    if (category != null) query['category'] = category;
    if (sortBy != null) query['sort-by'] = sortBy;

    try {
      final response = await get(
        '/games',
        query: query.isEmpty ? null : query, contentType: 'text/plain',
      );

      final body = _checkResponse(response);

      if (body is! List) {
        throw ApiException('Resposta inválida do servidor.');
      }

      return body
          .map((item) => GameModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Não foi possível carregar os jogos. Verifique sua conexão e tente novamente.');
    }
  }

  Future<GameDetailModel> fetchGameDetail(int id) async {
    try {
      final response = await get(
        '/game',
        query: {'id': id.toString()}, contentType: 'text/plain',
      );

      final body = _checkResponse(response);

      if (body is! Map<String, dynamic>) {
        throw ApiException('Resposta inválida do servidor.');
      }

      return GameDetailModel.fromJson(body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          'Não foi possível carregar os detalhes. Verifique sua conexão e tente novamente.');
    }
  }

  dynamic _checkResponse(Response response) {
    // statusCode == null => no hubo conexión o se agotó el tiempo
    if (response.statusCode == null) {
      throw ApiException(
          'Sem conexão com o servidor. Verifique sua internet e tente novamente.');
    }
    if (response.statusCode == 404) {
      throw ApiException('Conteúdo não encontrado.');
    }
    if (response.hasError) {
      throw ApiException(
          'O servidor retornou um erro (código ${response.statusCode}).');
    }

    dynamic body = response.body;
    if (body == null) throw ApiException('O servidor retornou uma resposta vazia.');

    // Si llegó como texto, intentamos decodificarlo manualmente.
    if (body is String) {
      try {
        body = jsonDecode(body);
      } catch (_) {
        throw ApiException('Resposta inválida do servidor.');
      }
    }
    return body;
  }
}