import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// campo de texto padrao do app
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.controller,
    required this.rotulo,
    required this.icone,
    this.obscuro = false,
    this.validator,
    this.teclado,
    this.sufixo,
    this.acao,
    this.aoEnviar,
  });

  final TextEditingController controller;
  final String rotulo;
  final IconData icone;
  final bool obscuro;
  final String? Function(String?)? validator;
  final TextInputType? teclado;
  final Widget? sufixo;
  final TextInputAction? acao;
  final ValueChanged<String>? aoEnviar;

  OutlineInputBorder _borda(Color cor) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cor, width: Estilo.borda),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            rotulo.toUpperCase(),
            style: const TextStyle(
              color: AppColors.tinta,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscuro,
          keyboardType: teclado,
          validator: validator,
          textInputAction: acao,
          onFieldSubmitted: aoEnviar,
          style: const TextStyle(
            color: AppColors.tinta,
            fontWeight: FontWeight.w700,
          ),
          cursorColor: AppColors.rosa,
          decoration: InputDecoration(
            prefixIcon: Icon(icone, color: AppColors.tinta),
            suffixIcon: sufixo,
            filled: true,
            fillColor: AppColors.branco,
            enabledBorder: _borda(AppColors.tinta),
            focusedBorder: _borda(AppColors.rosa),
            errorBorder: _borda(AppColors.vermelho),
            focusedErrorBorder: _borda(AppColors.vermelho),
            errorStyle: const TextStyle(
              color: AppColors.vermelho,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
