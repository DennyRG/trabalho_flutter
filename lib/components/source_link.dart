import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/link_helper.dart';

class SourceLink extends StatelessWidget {
  const SourceLink({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: InkWell(
        onTap: () => openLink('https://www.freetogame.com'),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'Dados fornecidos por FreeToGame.com',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.red,
              fontSize: 12,
              decoration: TextDecoration.underline,
              decorationColor: AppTheme.red,
            ),
          ),
        ),
      ),
    );
  }
}