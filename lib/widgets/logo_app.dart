import 'package:flutter/material.dart';

import '../config.dart';
import '../theme/app_theme.dart';
import 'pop.dart';

// logo do app
class LogoApp extends StatelessWidget {
  const LogoApp({super.key, this.tamanho = 84, this.mostrarNome = true});

  final double tamanho;
  final bool mostrarNome;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Inclinado(
          graus: -8,
          child: Container(
            width: tamanho,
            height: tamanho,
            decoration: BoxDecoration(
              color: AppColors.amarelo,
              borderRadius: BorderRadius.circular(tamanho * 0.26),
              border: Border.all(color: AppColors.tinta, width: Estilo.borda),
              boxShadow: const [
                BoxShadow(
                    color: AppColors.rosa, offset: Offset(6, 6), blurRadius: 0),
              ],
            ),
            child: Icon(
              Icons.check_rounded,
              color: AppColors.tinta,
              size: tamanho * 0.7,
            ),
          ),
        ),
        if (mostrarNome) ...[
          const SizedBox(height: 16),
          TituloPop(
            AppConfig.nomeApp,
            tamanho: tamanho * 0.5,
            corSombra: AppColors.azul,
          ),
        ],
      ],
    );
  }
}
