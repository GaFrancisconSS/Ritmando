import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/tarefa.dart';
import '../models/usuario.dart';
import '../utils/date_helpers.dart';
import '../utils/text_helpers.dart';

// pendentes primeiro depois concluidas. dentro de cada grupo ordem alfabetica
int compararTarefas(Tarefa a, Tarefa b) {
  if (a.concluida != b.concluida) return a.concluida ? 1 : -1;
  final porNome = normalizar(a.titulo).compareTo(normalizar(b.titulo));
  if (porNome != 0) return porNome;
  return a.titulo.compareTo(b.titulo);
}

// as tarefas ficam no Firestore em usuarios/{uid}/tarefas
// o service escuta a colecao e guarda uma copia local separada por dia
// usarFirebase = false e usado nos testes (tudo em memoria)
class TarefaService extends ChangeNotifier {
  TarefaService({this.usarFirebase = true});

  static final TarefaService instance = TarefaService();

  final bool usarFirebase;

  // chave "email|aaaa-mm-dd"
  final Map<String, List<Tarefa>> _tarefas = {};
  int _sequencia = 0;

  Usuario? _usuario;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _assinatura;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_usuario!.uid)
          .collection('tarefas');

  String _chave(String dono, DateTime dia) =>
      '${dono.toLowerCase()}|${chaveData(dia)}';

  void ouvirTarefas(Usuario usuario) {
    pararDeOuvir();
    _usuario = usuario;
    if (!usarFirebase) return;

    _assinatura = _colecao.snapshots().listen((snapshot) {
      _tarefas.clear();
      for (final doc in snapshot.docs) {
        final dados = doc.data();
        final chave = '${usuario.email.toLowerCase()}|${dados['data']}';
        _tarefas.putIfAbsent(chave, () => <Tarefa>[]).add(Tarefa(
              id: doc.id,
              titulo: (dados['titulo'] ?? '') as String,
              concluida: (dados['concluida'] ?? false) as bool,
            ));
      }
      notifyListeners();
    }, onError: (Object erro) {
      debugPrint('Erro ao ler tarefas: $erro');
    });
  }

  void pararDeOuvir() {
    _assinatura?.cancel();
    _assinatura = null;
    _usuario = null;
    _tarefas.clear();
  }

  // ja devolve ordenada
  List<Tarefa> tarefasDoDia(String dono, DateTime dia) {
    final lista =
        List<Tarefa>.of(_tarefas[_chave(dono, dia)] ?? const <Tarefa>[]);
    lista.sort(compararTarefas);
    return lista;
  }

  int pendentesDoDia(String dono, DateTime dia) =>
      (_tarefas[_chave(dono, dia)] ?? const <Tarefa>[])
          .where((t) => !t.concluida)
          .length;

  int concluidasDoDia(String dono, DateTime dia) =>
      (_tarefas[_chave(dono, dia)] ?? const <Tarefa>[])
          .where((t) => t.concluida)
          .length;

  List<DateTime> diasComTarefas(String dono) {
    final prefixo = '${dono.toLowerCase()}|';
    final dias = <DateTime>[];
    _tarefas.forEach((chave, lista) {
      if (chave.startsWith(prefixo) && lista.isNotEmpty) {
        // a chave termina com aaaa-mm-dd
        final partes = chave.substring(prefixo.length).split('-');
        dias.add(DateTime(
          int.parse(partes[0]),
          int.parse(partes[1]),
          int.parse(partes[2]),
        ));
      }
    });
    dias.sort();
    return dias;
  }

  Tarefa? _buscar(String dono, DateTime dia, String id) {
    for (final t in _tarefas[_chave(dono, dia)] ?? const <Tarefa>[]) {
      if (t.id == id) {
        return t;
      }
    }
    return null;
  }

  // null = ok senao retorna o erro
  String? adicionar(String dono, DateTime dia, String titulo) {
    final texto = titulo.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (texto.isEmpty) return 'Digite o nome da tarefa.';
    if (texto.length > 80) return 'Use no máximo 80 caracteres.';

    final lista = _tarefas[_chave(dono, dia)] ?? const <Tarefa>[];
    final repetida =
        lista.any((t) => normalizar(t.titulo) == normalizar(texto));
    if (repetida) return 'Essa tarefa já existe neste dia.';

    if (usarFirebase && _usuario != null) {
      // tarefa nova sempre comeca como nao concluida
      _colecao.add({
        'titulo': texto,
        'concluida': false,
        'data': chaveData(dia),
        'criadaEm': FieldValue.serverTimestamp(),
      });
    } else {
      _tarefas.putIfAbsent(_chave(dono, dia), () => <Tarefa>[]).add(Tarefa(
            id: '${DateTime.now().microsecondsSinceEpoch}-${_sequencia++}',
            titulo: texto,
          ));
      notifyListeners();
    }
    return null;
  }

  void alternarConclusao(String dono, DateTime dia, String id) {
    final tarefa = _buscar(dono, dia, id);
    if (tarefa == null) return;

    if (usarFirebase && _usuario != null) {
      _colecao.doc(id).update({'concluida': !tarefa.concluida});
    } else {
      tarefa.concluida = !tarefa.concluida;
      notifyListeners();
    }
  }

  // remove e retorna a tarefa pro desfazer
  Tarefa? remover(String dono, DateTime dia, String id) {
    final tarefa = _buscar(dono, dia, id);
    if (tarefa == null) return null;

    // tira da lista local antes senao o Dismissible da erro
    _tarefas[_chave(dono, dia)]!.remove(tarefa);
    notifyListeners();

    if (usarFirebase && _usuario != null) {
      _colecao.doc(id).delete();
    }
    return tarefa;
  }

  void restaurar(String dono, DateTime dia, Tarefa tarefa) {
    if (usarFirebase && _usuario != null) {
      // recria o documento com o mesmo id
      _colecao.doc(tarefa.id).set({
        'titulo': tarefa.titulo,
        'concluida': tarefa.concluida,
        'data': chaveData(dia),
        'criadaEm': FieldValue.serverTimestamp(),
      });
    } else {
      _tarefas.putIfAbsent(_chave(dono, dia), () => <Tarefa>[]).add(tarefa);
      notifyListeners();
    }
  }
}
