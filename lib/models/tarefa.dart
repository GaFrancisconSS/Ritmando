class Tarefa {
  Tarefa({
    required this.id,
    required this.titulo,
    this.concluida = false, // comeca como pendente
    DateTime? criadaEm,
  }) : criadaEm = criadaEm ?? DateTime.now();

  final String id;
  final String titulo;
  bool concluida;
  final DateTime criadaEm;
}
