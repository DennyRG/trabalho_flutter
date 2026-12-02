import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

Future<void> openLink(String url) async {
  final uri = Uri.tryParse(url);

  if (url.isEmpty || uri == null) {
    _linkError();
    return;
  }

  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) _linkError();
  } catch (_) {
    _linkError();
  }
}

void _linkError() {
  Get.snackbar(
    'Link indisponível',
    'Não foi possível abrir o link.',
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppTheme.surfaceLight,
    colorText: Colors.white,
    margin: const EdgeInsets.all(12),
  );
}