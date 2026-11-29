import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../services/auth_service.dart';
import '../services/tarefa_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/calendario_neon.dart';
import '../widgets/pop.dart';
import 'tarefas_screen.dart';
import 'todas_tarefas_screen.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _diaSelecionado = apenasData(DateTime.now());

  // altura dos blocos de resumo
  double _alturaBento = 170;

  @override
  void initState() {
    super.initState();
    // se nao tiver ninguem logado volta pro login
    if (AuthService.instance.usuarioAtual == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (rota) => false);
        }
      });
    }
  }

  Future<void> _sair() async {
    await AuthService.instance.sair();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (rota) => false);
  }

  void _abrirTodasTarefas() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TodasTarefasScreen()),
    );
  }

  void _abrirTarefas() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TarefasScreen(dia: _diaSelecionado)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioAtual;
    if (usuario == null) {
      return const Scaffold(body: FundoPop(child: SizedBox()));
    }
    final servico = TarefaService.instance;

    return Scaffold(
      body: FundoPop(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: servico,
            builder: (context, _) {
              final pendentes =
                  servico.pendentesDoDia(usuario.email, _diaSelecionado);
              final concluidas =
                  servico.concluidasDoDia(usuario.email, _diaSelecionado);
              final tarefas =
                  servico.tarefasDoDia(usuario.email, _diaSelecionado);

              final tela = MediaQuery.sizeOf(context);
              // tela larga calendario na esquerda e o resto na direita
              final largo = tela.width >= 820;
              // tela baixa diminui fonte e espacamento
              final compacto = tela.height < 1000;
              final escala = (tela.height / 1000).clamp(0.82, 1.0);
              _alturaBento = compacto ? 126 : 170;
              final espaco = compacto ? 12.0 : 20.0;

              final cabecalho = _cabecalho(usuario.primeiroNome, compacto);
              final calendario = CalendarioNeon(
                compacto: compacto || largo,
                diaSelecionado: _diaSelecionado,
                aoSelecionar: (dia) {
                  setState(() {
                    _diaSelecionado = apenasData(dia);
                  });
                },
                pendentesDoDia: (dia) =>
                    servico.pendentesDoDia(usuario.email, dia),
                concluidasDoDia: (dia) =>
                    servico.concluidasDoDia(usuario.email, dia),
              );
              final resumo = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _bento(pendentes, concluidas),
                  const SizedBox(height: 14),
                  _blocoTitulos(tarefas),
                  SizedBox(height: espaco + 4),
                  _botoes(compacto),
                ],
              );

              Widget conteudo;
              if (largo) {
                // duas colunas
                conteudo = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cabecalho,
                    SizedBox(height: espaco),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 11, child: calendario),
                        const SizedBox(width: 24),
                        Expanded(flex: 9, child: resumo),
                      ],
                    ),
                  ],
                );
              } else {
                // celular uma coluna so
                conteudo = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cabecalho,
                    SizedBox(height: espaco),
                    calendario,
                    SizedBox(height: espaco + 4),
                    resumo,
                  ],
                );
              }

              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(escala),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, espaco, 20, espaco + 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: largo ? 1040 : 480),
                      child: conteudo,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _cabecalho(String nome, bool compacto) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Adesivo(
                    texto: 'Bem-vindo(a),',
                    cor: AppColors.lima,
                    graus: -3,
                  ),
                  const SizedBox(height: 8),
                  TituloPop('$nome!', tamanho: compacto ? 28 : 34),
                ],
              ),
            ),
            BotaoIcone(
              icone: Icons.logout,
              dica: 'Sair',
              cor: AppColors.amarelo,
              onPressed: _sair,
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Escolha um dia para ver suas tarefas',
          style: TextStyle(
            color: AppColors.tinta,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // blocos com o resumo do dia
  Widget _bento(int pendentes, int concluidas) {
    return Row(
      children: [
        Expanded(flex: 3, child: _blocoData()),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _blocoNumero(pendentes, 'a fazer', AppColors.rosa),
              const SizedBox(height: 12),
              _blocoNumero(concluidas, concluidas == 1 ? 'feita' : 'feitas',
                  AppColors.lima),
            ],
          ),
        ),
      ],
    );
  }

  Widget _botoes(bool compacto) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: BotaoPop(
            texto: 'Selecionar o dia',
            icone: Icons.arrow_forward,
            cor: AppColors.rosa,
            altura: compacto ? 52 : 58,
            onPressed: _abrirTarefas,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: BotaoPop(
            texto: 'Ver todas',
            icone: Icons.view_agenda,
            cor: AppColors.ciano,
            altura: compacto ? 52 : 58,
            onPressed: _abrirTodasTarefas,
          ),
        ),
      ],
    );
  }

  Widget _blocoData() {
    final ehHoje = mesmoDia(_diaSelecionado, DateTime.now());
    return SizedBox(
      height: _alturaBento,
      child: Bloco(
        cor: AppColors.azul,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    nomeDiaSemana(_diaSelecionado).toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.branco,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (ehHoje)
                  const Adesivo(
                    texto: 'Hoje',
                    cor: AppColors.amarelo,
                    graus: 8,
                    tamanhoFonte: 11,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              _diaSelecionado.day.toString().padLeft(2, '0'),
              style: TextStyle(
                color: AppColors.branco,
                fontSize: _alturaBento < 150 ? 46 : 64,
                fontWeight: FontWeight.w900,
                height: 0.9,
                shadows: const [
                  Shadow(color: AppColors.tinta, offset: Offset(3, 3)),
                ],
              ),
            ),
            Text(
              '${kMeses[_diaSelecionado.month - 1]} ${_diaSelecionado.year}'
                  .toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.branco,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blocoNumero(int numero, String rotulo, Color cor) {
    return SizedBox(
      height: (_alturaBento - 12) / 2,
      width: double.infinity,
      child: Bloco(
        cor: cor,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$numero',
              style: const TextStyle(
                color: AppColors.tinta,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            Text(
              rotulo.toUpperCase(),
              style: const TextStyle(
                color: AppColors.tinta,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // titulos das tarefas do dia em formato de etiqueta
  Widget _blocoTitulos(List<Tarefa> tarefas) {
    return Bloco(
      cor: AppColors.amarelo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TAREFAS DO DIA',
            style: TextStyle(
              color: AppColors.tinta,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          if (tarefas.isEmpty)
            const Text(
              'Nada por aqui ainda. Que tal criar uma? ✏️',
              style: TextStyle(
                color: AppColors.tinta,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: [
                for (int i = 0; i < tarefas.length; i++)
                  _etiquetaTarefa(tarefas[i], i),
              ],
            ),
        ],
      ),
    );
  }

  Widget _etiquetaTarefa(Tarefa t, int indice) {
    final cor =
        t.concluida ? AppColors.branco : AppColors.corDaTarefa(t.titulo);
    final corTexto = AppColors.textoSobre(cor);
    return Inclinado(
      // alterna a inclinacao de cada etiqueta
      graus: indice.isEven ? -1.5 : 1.5,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.tinta, width: 2.5),
          boxShadow: const [
            BoxShadow(
                color: AppColors.tinta, offset: Offset(2, 2), blurRadius: 0),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              t.concluida ? Icons.check_box : Icons.check_box_outline_blank,
              size: 16,
              color: corTexto,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                t.titulo,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: corTexto,
                  fontWeight: FontWeight.w800,
                  decoration: t.concluida ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
