import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// componentes visuais usados nas telas

// gira o widget alguns graus
class Inclinado extends StatelessWidget {
  const Inclinado({super.key, required this.graus, required this.child});

  final double graus;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(angle: graus * math.pi / 180, child: child);
  }
}

class Bloco extends StatelessWidget {
  const Bloco({
    super.key,
    required this.child,
    this.cor = AppColors.branco,
    this.padding = const EdgeInsets.all(16),
    this.sombra = Estilo.sombra,
    this.raio = Estilo.raio,
  });

  final Widget child;
  final Color cor;
  final EdgeInsetsGeometry padding;
  final Offset sombra;
  final double raio;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(raio),
        border: Border.all(color: AppColors.tinta, width: Estilo.borda),
        boxShadow: [
          BoxShadow(color: AppColors.tinta, offset: sombra, blurRadius: 0),
        ],
      ),
      child: child,
    );
  }
}

// botao que afunda quando aperta
class BotaoPop extends StatefulWidget {
  const BotaoPop({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cor = AppColors.amarelo,
    this.icone,
    this.altura = 58,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final IconData? icone;
  final double altura;

  @override
  State<BotaoPop> createState() => _BotaoPopState();
}

class _BotaoPopState extends State<BotaoPop> {
  bool _apertado = false;

  @override
  Widget build(BuildContext context) {
    final desativado = widget.onPressed == null;
    final cor = desativado ? const Color(0xFFD9D2C3) : widget.cor;
    final corTexto = AppColors.textoSobre(cor);
    final deslocamento = _apertado ? Estilo.sombra : Offset.zero;

    return GestureDetector(
      onTapDown: desativado ? null : (_) => setState(() => _apertado = true),
      onTapUp: desativado ? null : (_) => setState(() => _apertado = false),
      onTapCancel: () => setState(() => _apertado = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: widget.altura,
        transform:
            Matrix4.translationValues(deslocamento.dx, deslocamento.dy, 0),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(Estilo.raio),
          border: Border.all(color: AppColors.tinta, width: Estilo.borda),
          boxShadow: [
            BoxShadow(
              color: AppColors.tinta,
              offset: _apertado ? Offset.zero : Estilo.sombra,
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.texto.toUpperCase(),
                style: TextStyle(
                  color: corTexto,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              if (widget.icone != null) ...[
                const SizedBox(width: 10),
                Icon(widget.icone, color: corTexto, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BotaoIcone extends StatelessWidget {
  const BotaoIcone({
    super.key,
    required this.icone,
    required this.onPressed,
    this.cor = AppColors.branco,
    this.tamanho = 46,
    this.dica,
  });

  final IconData icone;
  final VoidCallback onPressed;
  final Color cor;
  final double tamanho;
  final String? dica;

  @override
  Widget build(BuildContext context) {
    final botao = GestureDetector(
      onTap: onPressed,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.tinta, width: Estilo.borda),
          boxShadow: const [
            BoxShadow(
                color: AppColors.tinta, offset: Offset(3, 3), blurRadius: 0),
          ],
        ),
        child:
            Icon(icone, color: AppColors.textoSobre(cor), size: tamanho * 0.5),
      ),
    );
    if (dica == null) return botao;
    return Tooltip(message: dica!, child: botao);
  }
}

class TituloPop extends StatelessWidget {
  const TituloPop(
    this.texto, {
    super.key,
    this.tamanho = 34,
    this.corSombra = AppColors.rosa,
  });

  final String texto;
  final double tamanho;
  final Color corSombra;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto.toUpperCase(),
      style: TextStyle(
        color: AppColors.tinta,
        fontSize: tamanho,
        fontWeight: FontWeight.w900,
        height: 1.05,
        letterSpacing: -0.5,
        shadows: [
          Shadow(color: corSombra, offset: const Offset(3, 3)),
        ],
      ),
    );
  }
}

// etiqueta tipo adesivo
class Adesivo extends StatelessWidget {
  const Adesivo({
    super.key,
    required this.texto,
    this.cor = AppColors.amarelo,
    this.graus = -4,
    this.tamanhoFonte = 13,
  });

  final String texto;
  final Color cor;
  final double graus;
  final double tamanhoFonte;

  @override
  Widget build(BuildContext context) {
    return Inclinado(
      graus: graus,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.tinta, width: 2.5),
          boxShadow: const [
            BoxShadow(
                color: AppColors.tinta, offset: Offset(2, 2), blurRadius: 0),
          ],
        ),
        child: Text(
          texto.toUpperCase(),
          style: TextStyle(
            color: AppColors.textoSobre(cor),
            fontSize: tamanhoFonte,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

// fundo com pontinhos e formas
class FundoPop extends StatelessWidget {
  const FundoPop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.fundo,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: CustomPaint(painter: _PontinhosPainter())),
          const Positioned(
            top: -60,
            right: -50,
            child: _Forma(tamanho: 190, cor: AppColors.amarelo, redonda: true),
          ),
          const Positioned(
            bottom: -40,
            left: -40,
            child: Inclinado(
              graus: 20,
              child: _Forma(tamanho: 150, cor: AppColors.rosa),
            ),
          ),
          const Positioned(
            top: 180,
            left: -22,
            child: _Forma(tamanho: 60, cor: AppColors.azul, redonda: true),
          ),
          const Positioned(
            bottom: 140,
            right: -18,
            child: Inclinado(
              graus: -15,
              child: _Forma(tamanho: 56, cor: AppColors.lima),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Forma extends StatelessWidget {
  const _Forma(
      {required this.tamanho, required this.cor, this.redonda = false});

  final double tamanho;
  final Color cor;
  final bool redonda;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: cor,
        shape: redonda ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: redonda ? null : BorderRadius.circular(24),
        border: Border.all(color: AppColors.tinta, width: Estilo.borda),
      ),
    );
  }
}

// grade de pontinhos
class _PontinhosPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()..color = AppColors.tinta.withAlpha(28);
    const espaco = 22.0;
    for (double x = espaco / 2; x < size.width; x += espaco) {
      for (double y = espaco / 2; y < size.height; y += espaco) {
        canvas.drawCircle(Offset(x, y), 1.4, pincel);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
