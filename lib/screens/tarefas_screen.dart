import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../services/auth_service.dart';
import '../services/tarefa_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/pop.dart';

// tela com as tarefas do dia selecionado
class TarefasScreen extends StatefulWidget {
  const TarefasScreen({super.key, required this.dia});

  final DateTime dia;

  @override
  State<TarefasScreen> createState() => _TarefasScreenState();
}

class _TarefasScreenState extends State<TarefasScreen> {
  final TarefaService _servico = TarefaService.instance;

  String get _dono => AuthService.instance.usuarioAtual?.email ?? '';

  void _remover(Tarefa tarefa) {
    final removida = _servico.remover(_dono, widget.dia, tarefa.id);
    if (removida == null) {
      return;
    }
    final mensageiro = ScaffoldMessenger.of(context);
    mensageiro.hideCurrentSnackBar();
    mensageiro.showSnackBar(
      SnackBar(
        content: Text('Tarefa "${removida.titulo}" removida'),
        action: SnackBarAction(
          label: 'DESFAZER',
          onPressed: () {
            _servico.restaurar(_dono, widget.dia, removida);
          },
        ),
      ),
    );
  }

  void _abrirDialogoNovaTarefa() {
    showDialog(
      context: context,
      builder: (_) => _DialogoNovaTarefa(dono: _dono, dia: widget.dia),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioAtual;
    final nome = usuario == null ? '' : usuario.primeiroNome;

    return Scaffold(
      floatingActionButton: _BotaoAdicionar(onTap: _abrirDialogoNovaTarefa),
      body: FundoPop(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _servico,
            builder: (context, _) {
              final tarefas = _servico.tarefasDoDia(_dono, widget.dia);
              final pendentes = tarefas.where((t) => !t.concluida).toList();
              final concluidas = tarefas.where((t) => t.concluida).toList();
              double progresso = 0;
              if (tarefas.isNotEmpty) {
                progresso = concluidas.length / tarefas.length;
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                    children: [
                      Row(
                        children: [
                          BotaoIcone(
                            icone: Icons.arrow_back,
                            dica: 'Voltar',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Bem-vindo(a), $nome!',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.tinta,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TituloPop(
                        'Dia ${formatarData(widget.dia)}',
                        tamanho: 30,
                        corSombra: AppColors.ciano,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Adesivo(
                          texto: nomeDiaSemana(widget.dia),
                          cor: AppColors.lima,
                          graus: -3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _barraProgresso(
                          progresso, concluidas.length, tarefas.length),
                      const SizedBox(height: 26),
                      if (tarefas.isEmpty) _estadoVazio(),
                      if (pendentes.isNotEmpty) ...[
                        _tituloSecao(
                            'A fazer', pendentes.length, AppColors.rosa),
                        for (int i = 0; i < pendentes.length; i++)
                          _postIt(pendentes[i], i),
                      ],
                      if (concluidas.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _tituloSecao(
                            'Feito', concluidas.length, AppColors.lima),
                        for (int i = 0; i < concluidas.length; i++)
                          _postIt(concluidas[i], i),
                      ],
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

  // barra de progresso do dia
  Widget _barraProgresso(double progresso, int feitas, int total) {
    final porcentagem = (progresso * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$feitas de $total concluídas'.toUpperCase(),
              style: const TextStyle(
                color: AppColors.tinta,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            Text(
              '$porcentagem%',
              style: const TextStyle(
                color: AppColors.tinta,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 26,
          decoration: BoxDecoration(
            color: AppColors.branco,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.tinta, width: Estilo.borda),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.tinta, offset: Offset(3, 3), blurRadius: 0),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 300),
                widthFactor: progresso,
                heightFactor: 1,
                child: Container(color: AppColors.lima),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _estadoVazio() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Inclinado(
        graus: 2,
        child: Bloco(
          cor: AppColors.branco,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: const [
              Text('📝', style: TextStyle(fontSize: 46)),
              SizedBox(height: 8),
              Text(
                'NENHUMA TAREFA AINDA',
                style: TextStyle(
                  color: AppColors.tinta,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Toque no + amarelo para adicionar a primeira.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.tinta,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tituloSecao(String titulo, int quantidade, Color cor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Adesivo(texto: titulo, cor: cor, graus: -2, tamanhoFonte: 15),
          const SizedBox(width: 10),
          Text(
            '($quantidade)',
            style: const TextStyle(
              color: AppColors.tinta,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // cada tarefa aparece como um post-it
  Widget _postIt(Tarefa tarefa, int indice) {
    final feita = tarefa.concluida;
    final cor = feita ? AppColors.branco : AppColors.corDaTarefa(tarefa.titulo);
    final corTexto = AppColors.textoSobre(cor);
    final graus = indice.isEven ? -0.8 : 0.8;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Dismissible(
        key: ValueKey(tarefa.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _remover(tarefa),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.vermelho,
            borderRadius: BorderRadius.circular(Estilo.raio),
            border: Border.all(color: AppColors.tinta, width: Estilo.borda),
          ),
          child: const Icon(Icons.delete, color: AppColors.branco, size: 28),
        ),
        child: Inclinado(
          graus: graus,
          child: GestureDetector(
            onTap: () =>
                _servico.alternarConclusao(_dono, widget.dia, tarefa.id),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Bloco(
                  cor: cor,
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: feita ? AppColors.lima : AppColors.branco,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.tinta, width: Estilo.borda),
                        ),
                        child: feita
                            ? const Icon(Icons.check,
                                color: AppColors.tinta, size: 20)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tarefa.titulo,
                              style: TextStyle(
                                color: feita
                                    ? AppColors.tinta.withAlpha(130)
                                    : corTexto,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                decoration:
                                    feita ? TextDecoration.lineThrough : null,
                                decorationThickness: 2.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              feita ? 'Concluída' : 'Em andamento',
                              style: TextStyle(
                                color: feita
                                    ? AppColors.tinta.withAlpha(130)
                                    : corTexto,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      BotaoIcone(
                        icone: Icons.delete_outline,
                        tamanho: 38,
                        dica: 'Excluir',
                        cor: AppColors.branco,
                        onPressed: () => _remover(tarefa),
                      ),
                    ],
                  ),
                ),
                // carimbo nas concluidas
                if (feita)
                  const Positioned(
                    right: 56,
                    top: -10,
                    child: Adesivo(
                      texto: 'Feito!',
                      cor: AppColors.lima,
                      graus: 10,
                      tamanhoFonte: 11,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// botao de adicionar tarefa
class _BotaoAdicionar extends StatelessWidget {
  const _BotaoAdicionar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Adicionar tarefa',
      child: GestureDetector(
        onTap: onTap,
        child: Inclinado(
          graus: -6,
          child: Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: AppColors.amarelo,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.tinta, width: Estilo.borda),
              boxShadow: const [
                BoxShadow(
                    color: AppColors.tinta,
                    offset: Offset(5, 5),
                    blurRadius: 0),
              ],
            ),
            child: const Icon(Icons.add, color: AppColors.tinta, size: 38),
          ),
        ),
      ),
    );
  }
}

// dialog para adicionar tarefa (showDialog)
class _DialogoNovaTarefa extends StatefulWidget {
  const _DialogoNovaTarefa({required this.dono, required this.dia});

  final String dono;
  final DateTime dia;

  @override
  State<_DialogoNovaTarefa> createState() => _DialogoNovaTarefaState();
}

class _DialogoNovaTarefaState extends State<_DialogoNovaTarefa> {
  final TextEditingController _controlador = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _salvar() {
    final erro = TarefaService.instance
        .adicionar(widget.dono, widget.dia, _controlador.text);
    if (erro != null) {
      setState(() {
        _erro = erro;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  OutlineInputBorder _borda(Color cor) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cor, width: Estilo.borda),
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Bloco(
          cor: AppColors.fundo,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: TituloPop('Nova tarefa',
                        tamanho: 26, corSombra: AppColors.amarelo),
                  ),
                  const SizedBox(width: 8),
                  Adesivo(
                    texto: formatarData(widget.dia),
                    cor: AppColors.ciano,
                    graus: 4,
                    tamanhoFonte: 11,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _controlador,
                autofocus: true,
                maxLength: 80,
                style: const TextStyle(
                  color: AppColors.tinta,
                  fontWeight: FontWeight.w700,
                ),
                cursorColor: AppColors.rosa,
                onSubmitted: (_) => _salvar(),
                onChanged: (_) {
                  if (_erro != null) {
                    setState(() {
                      _erro = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Ex.: Estudar Flutter',
                  hintStyle: TextStyle(color: AppColors.tinta.withAlpha(110)),
                  errorText: _erro,
                  errorStyle: const TextStyle(
                    color: AppColors.vermelho,
                    fontWeight: FontWeight.w700,
                  ),
                  counterStyle: const TextStyle(
                    color: AppColors.tinta,
                    fontWeight: FontWeight.w700,
                  ),
                  filled: true,
                  fillColor: AppColors.branco,
                  enabledBorder: _borda(AppColors.tinta),
                  focusedBorder: _borda(AppColors.rosa),
                  errorBorder: _borda(AppColors.vermelho),
                  focusedErrorBorder: _borda(AppColors.vermelho),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: BotaoPop(
                      texto: 'Cancelar',
                      cor: AppColors.branco,
                      altura: 50,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: BotaoPop(
                      texto: 'Adicionar tarefa',
                      cor: AppColors.rosa,
                      altura: 50,
                      onPressed: _salvar,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
