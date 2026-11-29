import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/campo_texto.dart';
import '../widgets/logo_app.dart';
import '../widgets/pop.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const rota = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _chaveForm = GlobalKey<FormState>();
  final _controleEmail = TextEditingController();
  final _controleSenha = TextEditingController();

  bool _mostrarSenha = false;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _controleEmail.dispose();
    _controleSenha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_carregando) return;
    if (!_chaveForm.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    final erro = await AuthService.instance.entrar(
      email: _controleEmail.text,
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

    // vai pro calendario e tira o login da pilha
    Navigator.pushNamedAndRemoveUntil(context, '/calendario', (rota) => false);
  }

  Future<void> _abrirCadastro() async {
    final resultado = await Navigator.pushNamed(context, '/cadastro');
    if (!mounted) return;

    // se voltou do cadastro com o email ja preenche
    if (resultado is String) {
      setState(() {
        _controleEmail.text = resultado;
        _controleSenha.clear();
        _erro = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoPop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    const LogoApp(tamanho: 70),
                    const SizedBox(height: 28),
                    Bloco(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _chaveForm,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: TituloPop('Entrar', tamanho: 30),
                                ),
                                const SizedBox(width: 8),
                                const Adesivo(
                                  texto: 'Oi de novo!',
                                  cor: AppColors.lima,
                                  graus: 5,
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            CampoTexto(
                              controller: _controleEmail,
                              rotulo: 'E-mail',
                              icone: Icons.alternate_email,
                              teclado: TextInputType.emailAddress,
                              validator: validarEmail,
                              acao: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            CampoTexto(
                              controller: _controleSenha,
                              rotulo: 'Senha',
                              icone: Icons.key,
                              obscuro: !_mostrarSenha,
                              validator: validarSenha,
                              acao: TextInputAction.done,
                              aoEnviar: (_) => _entrar(),
                              sufixo: IconButton(
                                icon: Icon(
                                  _mostrarSenha
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.tinta,
                                ),
                                onPressed: () {
                                  setState(
                                      () => _mostrarSenha = !_mostrarSenha);
                                },
                              ),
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
                              texto: _carregando ? 'Entrando...' : 'Entrar',
                              icone: Icons.arrow_forward,
                              cor: AppColors.rosa,
                              onPressed: _carregando ? null : _entrar,
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 0,
                              runSpacing: 8,
                              children: [
                                const Text(
                                  'Não é cadastrado?',
                                  style: TextStyle(
                                    color: AppColors.tinta,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: _abrirCadastro,
                                  child: const Adesivo(
                                    texto: 'Cadastre-se',
                                    cor: AppColors.amarelo,
                                    graus: -3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
