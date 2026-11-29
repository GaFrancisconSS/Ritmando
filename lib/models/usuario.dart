class Usuario {
  const Usuario({required this.uid, required this.nome, required this.email});

  final String uid; // id do usuario no Firebase Auth
  final String nome;
  final String email;

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;
}
