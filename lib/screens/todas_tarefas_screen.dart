import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../services/auth_service.dart';
import '../services/tarefa_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/pop.dart';
import 'tarefas_screen.dart';

enum Filtro { todas, pendentes, concluidas }

// lista com as tarefas de todos os dias
class TodasTarefasScreen extends StatefulWidget {
  const TodasTarefasScreen({super.key});

  @override
  State<TodasTarefasScreen> createState() => _TodasTarefasScreenState();
}

class _TodasTarefasScreenState extends State<TodasTarefasScreen> {
  final TarefaService _servico = TarefaService.instance;
  Filtro _filtro = Filtro.todas;

  String get _dono => AuthService.instance.usuarioAtual?.email ?? '';

  List<Tarefa> _filtrar(List<Tarefa> tarefas) {
    switch (_filtro) {
      case Filtro.pendentes:
        return tarefas.where((t) => !t.concluida).toList();
      case Filtro.concluidas:
        return tarefas.where((t) => t.concluida).toList();
      case Filtro.todas:
        return tarefas;
    }
  }

  void _abrirDia(DateTime dia) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TarefasScreen(dia: dia)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoPop(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _servico,
            builder: (context, _) {
              final dias = _servico.diasComTarefas(_dono);

              final grupos = <MapEntry<DateTime, List<Tarefa>>>[];
              int total = 0;
              int pendentes = 0;
              for (final dia in dias) {
                final tarefas = _servico.tarefasDoDia(_dono, dia);
                total += tarefas.length;
                pendentes += tarefas.where((t) => !t.concluida).length;
                final filtradas = _filtrar(tarefas);
                if (filtradas.isNotEmpty) {
                  grupos.add(MapEntry(dia, filtradas));
                }
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                    children: [
                      Row(
                        children: [
                          BotaoIcone(
                            icone: Icons.arrow_back,
                            dica: 'Voltar',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: TituloPop(
                              'Todas as tarefas',
                              tamanho: 26,
                              corSombra: AppColors.amarelo,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                              child: _numero(total, 'tarefas', AppColors.azul)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: _numero(
                                  dias.length, 'dias', AppColors.amarelo)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: _numero(
                                  pendentes, 'a fazer', AppColors.rosa)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // filtros
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _chipFiltro('Todas', Filtro.todas, AppColors.ciano),
                          _chipFiltro(
                              'A fazer', Filtro.pendentes, AppColors.rosa),
                          _chipFiltro(
                              'Feitas', Filtro.concluidas, AppColors.lima),
                        ],
                      ),
                      const SizedBox(height: 22),
                      if (grupos.isEmpty) _estadoVazio(),
                      for (int i = 0; i < grupos.length; i++)
                        _cartaoDia(grupos[i].key, grupos[i].value, i),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _numero(int numero, String rotulo, Color cor) {
    return Bloco(
      cor: cor,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      sombra: const Offset(4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$numero',
            style: TextStyle(
              color: AppColors.textoSobre(cor),
              fontSize: 26,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rotulo.toUpperCase(),
            style: TextStyle(
              color: AppColors.textoSobre(cor),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipFiltro(String texto, Filtro filtro, Color cor) {
    final marcado = _filtro == filtro;
    return GestureDetector(
      onTap: () => setState(() => _filtro = filtro),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        transform:
            Matrix4.translationValues(marcado ? 2 : 0, marcado ? 2 : 0, 0),
        decoration: BoxDecoration(
          color: marcado ? cor : AppColors.branco,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.tinta, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.tinta,
              offset: marcado ? const Offset(1, 1) : const Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          texto.toUpperCase(),
          style: const TextStyle(
            color: AppColors.tinta,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }

  Widget _estadoVazio() {
    String mensagem = 'Você ainda não tem tarefas.';
    if (_filtro == Filtro.pendentes) {
      mensagem = 'Nada a fazer. Parabéns! 🎉';
    } else if (_filtro == Filtro.concluidas) {
      mensagem = 'Nenhuma tarefa concluída ainda.';
    }
    return Inclinado(
      graus: -1.5,
      child: Bloco(
        padding: const EdgeInsets.all(24),
        child: Text(
          mensagem.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.tinta,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _cartaoDia(DateTime dia, List<Tarefa> tarefas, int indice) {
    final hoje = apenasData(DateTime.now());
    final ehHoje = mesmoDia(dia, hoje);
    final temPendente = tarefas.any((t) => !t.concluida);
    final atrasado = dia.isBefore(hoje) && temPendente;
    // cor diferente pra cada dia
    final corSelo = AppColors.paleta[indice % AppColors.paleta.length];

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Bloco(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // tocando no cabecalho abre o dia
            GestureDetector(
              onTap: () => _abrirDia(dia),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom:
                        BorderSide(color: AppColors.tinta, width: Estilo.borda),
                  ),
                ),
                child: Row(
                  children: [
                    Inclinado(
                      graus: indice.isEven ? -5 : 5,
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: corSelo,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.tinta, width: Estilo.borda),
                          boxShadow: const [
                            BoxShadow(
                                color: AppColors.tinta,
                                offset: Offset(3, 3),
                                blurRadius: 0),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              dia.day.toString().padLeft(2, '0'),
                              style: TextStyle(
                                color: AppColors.textoSobre(corSelo),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                            ),
                            Text(
                              kMeses[dia.month - 1]
                                  .substring(0, 3)
                                  .toUpperCase(),
                              style: TextStyle(
                                color: AppColors.textoSobre(corSelo),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatarData(dia),
                            style: const TextStyle(
                              color: AppColors.tinta,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            nomeDiaSemana(dia),
                            style: const TextStyle(
                              color: AppColors.tinta,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ehHoje)
                      const Adesivo(texto: 'Hoje', cor: AppColors.amarelo)
                    else if (atrasado)
                      const Adesivo(
                          texto: 'Atrasado', cor: AppColors.vermelho, graus: 4),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, color: AppColors.tinta),
                  ],
                ),
              ),
            ),
            for (final t in tarefas)
              GestureDetector(
                onTap: () => _servico.alternarConclusao(_dono, dia, t.id),
                child: Container(
                  color: Colors.transparent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: t.concluida
                              ? AppColors.lima
                              : AppColors.corDaTarefa(t.titulo),
                          borderRadius: BorderRadius.circular(6),
                          border:
                              Border.all(color: AppColors.tinta, width: 2.5),
                        ),
                        child: t.concluida
                            ? const Icon(Icons.check,
                                size: 14, color: AppColors.tinta)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t.titulo,
                          style: TextStyle(
                            color: t.concluida
                                ? AppColors.tinta.withAlpha(120)
                                : AppColors.tinta,
                            fontWeight: FontWeight.w800,
                            decoration:
                                t.concluida ? TextDecoration.lineThrough : null,
                            decorationThickness: 2.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
