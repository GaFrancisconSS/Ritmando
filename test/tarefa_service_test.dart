import 'package:agenda_tarefas/services/tarefa_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dono = 'aluno@uniube.br';
  final dia = DateTime(2026, 11, 5);

  group('TarefaService', () {
    late TarefaService servico;

    setUp(() {
      // servico so em memoria
      servico = TarefaService(usarFirebase: false);
    });

    test('tarefa nova começa como não concluída', () {
      servico.adicionar(dono, dia, 'Estudar');
      expect(servico.tarefasDoDia(dono, dia).first.concluida, isFalse);
    });

    test('ordena pendentes primeiro e depois concluídas, em ordem alfabética',
        () {
      for (final titulo in [
        'Zumba',
        'estudar',
        'Álgebra',
        'Beber água',
        'correr'
      ]) {
        servico.adicionar(dono, dia, titulo);
      }
      for (final t in servico.tarefasDoDia(dono, dia)) {
        if (t.titulo == 'Zumba' || t.titulo == 'Beber água') {
          servico.alternarConclusao(dono, dia, t.id);
        }
      }
      final titulos =
          servico.tarefasDoDia(dono, dia).map((t) => t.titulo).toList();
      expect(titulos, ['Álgebra', 'correr', 'estudar', 'Beber água', 'Zumba']);
    });

    test('remover tira a tarefa da lista', () {
      servico.adicionar(dono, dia, 'Ler livro');
      final tarefa = servico.tarefasDoDia(dono, dia).first;
      final removida = servico.remover(dono, dia, tarefa.id);
      expect(removida, isNotNull);
      expect(servico.tarefasDoDia(dono, dia), isEmpty);
    });

    test('não aceita tarefa vazia', () {
      expect(servico.adicionar(dono, dia, '   '), isNotNull);
      expect(servico.tarefasDoDia(dono, dia), isEmpty);
    });

    test('não aceita tarefa repetida no mesmo dia', () {
      expect(servico.adicionar(dono, dia, 'Academia'), isNull);
      expect(servico.adicionar(dono, dia, 'academia'), isNotNull);
      expect(servico.tarefasDoDia(dono, dia).length, 1);
    });

    test('diasComTarefas lista os dias em ordem e ignora dias vazios', () {
      final ontem = DateTime(2026, 11, 4);
      final amanha = DateTime(2026, 11, 6);
      servico.adicionar(dono, amanha, 'B');
      servico.adicionar(dono, ontem, 'A');
      servico.adicionar(dono, dia, 'C');
      // removendo a unica tarefa do dia ele some da lista
      servico.remover(dono, dia, servico.tarefasDoDia(dono, dia).first.id);
      expect(servico.diasComTarefas(dono), [ontem, amanha]);
    });

    test('tarefas ficam separadas por dia', () {
      final amanha = DateTime(2026, 11, 6);
      servico.adicionar(dono, dia, 'Prova');
      servico.adicionar(dono, amanha, 'Trabalho');
      expect(servico.tarefasDoDia(dono, dia).map((t) => t.titulo), ['Prova']);
      expect(servico.tarefasDoDia(dono, amanha).map((t) => t.titulo),
          ['Trabalho']);
    });
  });
}
