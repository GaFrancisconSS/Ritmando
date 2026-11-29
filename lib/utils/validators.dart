final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

String? validarNome(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Informe seu nome.';
  if (texto.length < 2) return 'Nome muito curto.';
  return null;
}

String? validarEmail(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Informe seu e-mail.';
  if (!_emailRegex.hasMatch(texto)) return 'E-mail inválido.';
  return null;
}

String? validarSenha(String? valor) {
  final texto = valor ?? '';
  if (texto.isEmpty) return 'Informe sua senha.';
  if (texto.length < 6) return 'A senha precisa de pelo menos 6 caracteres.';
  return null;
}
