import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import 'tarefa_service.dart';

// cadastro e login com email e senha (Firebase Auth)
class AuthService extends ChangeNotifier {
  AuthService();

  static final AuthService instance = AuthService();

  // so acessa o Firebase quando precisar
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _banco => FirebaseFirestore.instance;

  Usuario? _usuarioAtual;
  Usuario? get usuarioAtual => _usuarioAtual;

  // retorna null se deu certo senao a mensagem de erro
  Future<String?> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      final user = credencial.user!;
      await user.updateDisplayName(nome.trim());

      // salva os dados do usuario no Firestore tambem
      await _banco.collection('usuarios').doc(user.uid).set({
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

      // o Firebase ja loga depois de cadastrar mas no app o usuario
      // volta pra tela de login entao deslogo aqui
      await _auth.signOut();
      return null;
    } on FirebaseAuthException catch (e) {
      return _traduzirErro(e.code);
    } catch (e) {
      return 'Erro ao cadastrar: $e';
    }
  }

  Future<String?> entrar({required String email, required String senha}) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      final user = credencial.user!;

      // busca o nome salvo no Firestore (se nao achar usa o displayName)
      String nome = user.displayName ?? '';
      final doc = await _banco.collection('usuarios').doc(user.uid).get();
      if (doc.exists && doc.data()?['nome'] != null) {
        nome = doc.data()!['nome'] as String;
      }
      if (nome.isEmpty) {
        nome = user.email ?? 'Usuário';
      }

      _usuarioAtual =
          Usuario(uid: user.uid, nome: nome, email: user.email ?? email);
      // comeca a ouvir as tarefas desse usuario
      TarefaService.instance.ouvirTarefas(_usuarioAtual!);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _traduzirErro(e.code);
    } catch (e) {
      return 'Erro ao entrar: $e';
    }
  }

  Future<void> sair() async {
    TarefaService.instance.pararDeOuvir();
    _usuarioAtual = null;
    notifyListeners();
    await _auth.signOut();
  }

  // traduz os erros do Firebase
  String _traduzirErro(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'weak-password':
        return 'Senha fraca. Use pelo menos 6 caracteres.';
      case 'user-not-found':
        return 'E-mail não cadastrado. Crie sua conta!';
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente de novo mais tarde.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Erro: $codigo';
    }
  }
}
