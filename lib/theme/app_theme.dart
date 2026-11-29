import 'package:flutter/material.dart';

// paleta do app cores fortes borda preta e sombra sem blur
class AppColors {
  static const Color fundo = Color(0xFFFFF1D6); // creme
  static const Color tinta = Color(0xFF151515); // bordas e textos
  static const Color branco = Colors.white;

  static const Color rosa = Color(0xFFFF4FA3);
  static const Color amarelo = Color(0xFFFFD23F);
  static const Color azul = Color(0xFF4361EE);
  static const Color lima = Color(0xFFB9F64B);
  static const Color laranja = Color(0xFFFF7A2F);
  static const Color roxo = Color(0xFF9B5DE5);
  static const Color ciano = Color(0xFF2EC4F1);
  static const Color vermelho = Color(0xFFFF3B3B);

  static const List<Color> paleta = [
    rosa,
    amarelo,
    azul,
    lima,
    laranja,
    roxo,
    ciano,
  ];

  // cor da tarefa calculada pelo titulo
  static Color corDaTarefa(String titulo) {
    int soma = 0;
    for (final c in titulo.toLowerCase().codeUnits) {
      soma += c;
    }
    return paleta[soma % paleta.length];
  }

  // texto preto ou branco dependendo do fundo
  static Color textoSobre(Color cor) =>
      cor.computeLuminance() > 0.3 ? tinta : branco;
}

class Estilo {
  static const double borda = 3;
  static const double raio = 16;
  static const Offset sombra = Offset(5, 5);
}

class AppTheme {
  static ThemeData get tema => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.rosa,
          brightness: Brightness.light,
          primary: AppColors.tinta,
          secondary: AppColors.rosa,
          surface: AppColors.fundo,
        ),
        scaffoldBackgroundColor: AppColors.fundo,
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.tinta,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          actionTextColor: AppColors.amarelo,
        ),
      );
}
