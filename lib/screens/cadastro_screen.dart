import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/campo_texto.dart';
import '../widgets/pop.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  static const rota = '/cadastro';

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _chaveForm = GlobalKey<FormState>();
  final _controleNome = TextEditingController();
  final _controleEmail = TextEditingController();
  final _controleSenha = TextEditingController();
  final _controleConfirmar = TextEditingController();

  bool _mostrarSenha = false;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _controleNome.dispose();
    _controleEmail.dispose();
    _controleSenha.dispose();
    _controleConfirmar.dispose();
    super.dispose();
  }

  // confere se as duas senhas sao iguais
  String? _validarConfirmacao(String? valor) {
    if (valor == null || valor.isEmpty) return 'Confirme sua senha.';
    if (valor != _controleSenha.text) return 'As senhas não conferem.';
    return null;
  }

  Future<void> _cadastrar() async {
    if (_carregando) return;
    if (!_chaveForm.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    final email = _controleEmail.text.trim().toLowerCase();
    final erro = await AuthService.instance.cadastrar(
      nome: _controleNome.text,
      email: email,
      senha: _controleSenha.text,
    );
    if (!mounted) return;

    if (erro != null) {
      setState(() {
        _erro = erro;
        _carregando = false;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Conta criada! Faça login.')),
    );
    // volta pro login ja com o email preenchido
    Navigator.pop(context, email);
  }

  @override
  Widget build(BuildContext context) {
    final iconeOlho = IconButton(
      icon: Icon(
        _mostrarSenha ? Icons.visibility_off : Icons.visibility,
        color: AppColors.tinta,
      ),
      onPressed: () => setState(() => _mostrarSenha = !_mostrarSenha),
    );

    return Scaffold(
      body: FundoPop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BotaoIcone(
                    icone: Icons.arrow_back,
                    dica: 'Voltar',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Bloco(
                        cor: AppColors.branco,
                        padding: const EdgeInsets.all(22),
                        child: Form(
                          key: _chaveForm,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const TituloPop(
                                'Criar conta',
                                tamanho: 30,
                                corSombra: AppColors.lima,
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Leva menos de um minuto ⚡',
                                style: TextStyle(
                                  color: AppColors.tinta,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 20),
                              CampoTexto(
                                controller: _controleNome,
                                rotulo: 'Nome',
                                icone: Icons.person,
                                validator: validarNome,
                                acao: TextInputAction.next,
                              ),
                              const SizedBox(height: 14),
                              CampoTexto(
                                controller: _controleEmail,
                                rotulo: 'E-mail',
                                icone: Icons.alternate_email,
                                teclado: TextInputType.emailAddress,
                                validator: validarEmail,
                                acao: TextInputAction.next,
                              ),
                              const SizedBox(height: 14),
                              CampoTexto(
                                controller: _controleSenha,
                                rotulo: 'Senha',
                                icone: Icons.key,
                                obscuro: !_mostrarSenha,
                                validator: validarSenha,
                                acao: TextInputAction.next,
                                sufixo: iconeOlho,
                              ),
                              const SizedBox(height: 14),
                              CampoTexto(
                                controller: _controleConfirmar,
                                rotulo: 'Confirmar senha',
                                icone: Icons.key_outlined,
                                obscuro: !_mostrarSenha,
                                validator: _validarConfirmacao,
                                acao: TextInputAction.done,
                                aoEnviar: (_) => _cadastrar(),
                              ),
                              if (_erro != null) ...[
                                const SizedBox(height: 16),
                                Bloco(
                                  cor: AppColors.vermelho,
                                  sombra: const Offset(3, 3),
                                  padding: const EdgeInsets.all(10),
                                  child: Text(
                                    _erro!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.branco,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              BotaoPop(
                                texto: _carregando
                                    ? 'Cadastrando...'
                                    : 'Cadastrar',
                                icone: Icons.check,
                                cor: AppColors.lima,
                                onPressed: _carregando ? null : _cadastrar,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
