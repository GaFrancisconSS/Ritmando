import 'package:flutter/material.dart';

import '../config.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_app.dart';
import '../widgets/pop.dart';

// tela inicial com nome e RA
class BoasVindasScreen extends StatelessWidget {
  const BoasVindasScreen({super.key});

  static const rota = '/';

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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: LogoApp(tamanho: 90)),
                    const SizedBox(height: 36),
                    const TituloPop('Bem-vindo(a)!', tamanho: 40),
                    const SizedBox(height: 18),
                    Inclinado(
                      graus: -2,
                      child: Bloco(
                        cor: AppColors.rosa,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ALUNO(A)',
                              style: TextStyle(
                                color: AppColors.tinta,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppConfig.nomeAluno,
                              style: const TextStyle(
                                color: AppColors.tinta,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Adesivo(
                              texto: 'MEU RA: ${AppConfig.raAluno}',
                              cor: AppColors.amarelo,
                              graus: 3,
                              tamanhoFonte: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      AppConfig.slogan,
                      style: TextStyle(
                        color: AppColors.tinta,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    BotaoPop(
                      texto: 'Começar',
                      icone: Icons.arrow_forward,
                      cor: AppColors.lima,
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/login'),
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
