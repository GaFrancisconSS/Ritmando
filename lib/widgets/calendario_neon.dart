import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import 'pop.dart';

// calendario feito sem pacote semana comecando no domingo
class CalendarioNeon extends StatefulWidget {
  const CalendarioNeon({
    super.key,
    required this.diaSelecionado,
    required this.aoSelecionar,
    required this.pendentesDoDia,
    required this.concluidasDoDia,
    this.compacto = false,
  });

  final bool compacto;

  final DateTime diaSelecionado;
  final ValueChanged<DateTime> aoSelecionar;
  final int Function(DateTime dia) pendentesDoDia;
  final int Function(DateTime dia) concluidasDoDia;

  @override
  State<CalendarioNeon> createState() => _CalendarioNeonState();
}

class _CalendarioNeonState extends State<CalendarioNeon> {
  late DateTime _mesVisivel;

  // quando true mostra o seletor de mes/ano no lugar dos dias
  bool _escolhendoMes = false;
  late int _anoNoSeletor;

  @override
  void initState() {
    super.initState();
    _mesVisivel =
        DateTime(widget.diaSelecionado.year, widget.diaSelecionado.month);
    _anoNoSeletor = _mesVisivel.year;
  }

  void _mudarMes(int quantidade) {
    setState(() {
      _mesVisivel = DateTime(_mesVisivel.year, _mesVisivel.month + quantidade);
      _anoNoSeletor = _mesVisivel.year;
    });
  }

  void _irParaHoje() {
    final hoje = apenasData(DateTime.now());
    setState(() {
      _mesVisivel = DateTime(hoje.year, hoje.month);
      _escolhendoMes = false;
    });
    widget.aoSelecionar(hoje);
  }

  void _alternarSeletor() {
    setState(() {
      _escolhendoMes = !_escolhendoMes;
      _anoNoSeletor = _mesVisivel.year;
    });
  }

  void _escolherMes(int mes) {
    setState(() {
      _mesVisivel = DateTime(_anoNoSeletor, mes);
      _escolhendoMes = false;
    });
  }

  // 10 anos antes e 10 depois
  Future<void> _escolherAno() async {
    final atual = DateTime.now().year;
    final ano = await showDialog<int>(
      context: context,
      builder: (contexto) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Bloco(
          cor: AppColors.fundo,
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TituloPop('Escolha o ano', tamanho: 22),
              const SizedBox(height: 14),
              SizedBox(
                width: 300,
                height: 300,
                child: GridView.count(
                  crossAxisCount: 3,
                  childAspectRatio: 1.8,
                  children: [
                    for (int a = atual - 10; a <= atual + 10; a++)
                      _botaoOpcao(
                        texto: '$a',
                        cor: AppColors.paleta[a % AppColors.paleta.length],
                        marcado: a == _anoNoSeletor,
                        aoTocar: () => Navigator.pop(contexto, a),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ano != null) {
      setState(() => _anoNoSeletor = ano);
    }
  }

  Widget _botaoOpcao({
    required String texto,
    required Color cor,
    required bool marcado,
    required VoidCallback aoTocar,
  }) {
    final fundo = marcado ? AppColors.tinta : cor;
    return Padding(
      padding: const EdgeInsets.all(5),
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.tinta, width: 2.5),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.tinta, offset: Offset(3, 3), blurRadius: 0),
            ],
          ),
          child: Text(
            texto.toUpperCase(),
            style: TextStyle(
              color: AppColors.textoSobre(fundo),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  // grade dos meses
  Widget _seletorMesAno() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            BotaoIcone(
              icone: Icons.chevron_left,
              tamanho: 38,
              onPressed: () => setState(() => _anoNoSeletor--),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _escolherAno,
                  child: Adesivo(
                    texto: '$_anoNoSeletor ▾',
                    cor: AppColors.ciano,
                    graus: 0,
                    tamanhoFonte: 17,
                  ),
                ),
              ),
            ),
            BotaoIcone(
              icone: Icons.chevron_right,
              tamanho: 38,
              onPressed: () => setState(() => _anoNoSeletor++),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          childAspectRatio: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (int m = 1; m <= 12; m++)
              _botaoOpcao(
                texto: kMeses[m - 1].substring(0, 3),
                cor: AppColors.paleta[(m - 1) % AppColors.paleta.length],
                marcado:
                    m == _mesVisivel.month && _anoNoSeletor == _mesVisivel.year,
                aoTocar: () => _escolherMes(m),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    // dia 0 do mes seguinte = ultimo dia desse mes
    final totalDias = DateTime(_mesVisivel.year, _mesVisivel.month + 1, 0).day;
    // espacos antes do dia 1
    final espacosAntes =
        DateTime(_mesVisivel.year, _mesVisivel.month, 1).weekday % 7;

    final celulas = <Widget>[];
    for (int i = 0; i < espacosAntes; i++) {
      celulas.add(const SizedBox());
    }
    for (int d = 1; d <= totalDias; d++) {
      final dia = DateTime(_mesVisivel.year, _mesVisivel.month, d);
      celulas.add(_celulaDia(dia, hoje));
    }

    return Bloco(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              BotaoIcone(
                icone: Icons.chevron_left,
                tamanho: 38,
                onPressed: () => _mudarMes(-1),
              ),
              const SizedBox(width: 8),
              // clicar no mes abre o seletor
              Expanded(
                child: GestureDetector(
                  onTap: _alternarSeletor,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.amarelo,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.tinta, width: 2.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            '${kMeses[_mesVisivel.month - 1]} ${_mesVisivel.year}'
                                .toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.tinta,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Icon(
                          _escolhendoMes
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          color: AppColors.tinta,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              BotaoIcone(
                icone: Icons.chevron_right,
                tamanho: 38,
                onPressed: () => _mudarMes(1),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _irParaHoje,
                child: const Adesivo(
                  texto: 'Hoje',
                  cor: AppColors.rosa,
                  graus: 6,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.compacto ? 8 : 14),
          if (_escolhendoMes) _seletorMesAno() else ..._gradeDias(celulas),
        ],
      ),
    );
  }

  List<Widget> _gradeDias(List<Widget> celulas) {
    return [
      Row(
        children: [
          for (int i = 0; i < 7; i++)
            Expanded(
              child: Text(
                kDiasSemanaCurtos[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: (i == 0 || i == 6) ? AppColors.rosa : AppColors.tinta,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      GridView(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisExtent: widget.compacto ? 44 : null,
        ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: celulas,
      ),
      SizedBox(height: widget.compacto ? 2 : 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _marcador(AppColors.rosa),
          const SizedBox(width: 6),
          const Text('a fazer', style: _estiloLegenda),
          const SizedBox(width: 16),
          _marcador(AppColors.lima),
          const SizedBox(width: 6),
          const Text('tudo feito', style: _estiloLegenda),
        ],
      ),
    ];
  }

  static const TextStyle _estiloLegenda = TextStyle(
    color: AppColors.tinta,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  Widget _marcador(Color cor) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.tinta, width: 1.5),
      ),
    );
  }

  Widget _celulaDia(DateTime dia, DateTime hoje) {
    final selecionado = mesmoDia(dia, widget.diaSelecionado);
    final ehHoje = mesmoDia(dia, hoje);
    final pendentes = widget.pendentesDoDia(dia);
    final concluidas = widget.concluidasDoDia(dia);

    // rosa = tem pendente verde = tudo feito
    Color? corMarcador;
    if (pendentes > 0) {
      corMarcador = selecionado ? AppColors.amarelo : AppColors.rosa;
    } else if (concluidas > 0) {
      corMarcador = AppColors.lima;
    }

    Color? fundo;
    if (selecionado) {
      fundo = AppColors.azul;
    } else if (ehHoje) {
      fundo = AppColors.amarelo;
    }

    return GestureDetector(
      onTap: () => widget.aoSelecionar(dia),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(10),
          border: fundo != null
              ? Border.all(color: AppColors.tinta, width: 2.5)
              : null,
          boxShadow: selecionado
              ? const [
                  BoxShadow(
                      color: AppColors.tinta,
                      offset: Offset(3, 3),
                      blurRadius: 0),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${dia.day}',
                style: TextStyle(
                  color: selecionado ? AppColors.branco : AppColors.tinta,
                  fontWeight: (selecionado || ehHoje)
                      ? FontWeight.w900
                      : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              if (corMarcador != null)
                _marcador(corMarcador)
              else
                const SizedBox(height: 9),
            ],
          ),
        ),
      ),
    );
  }
}
