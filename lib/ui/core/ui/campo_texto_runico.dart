import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class CampoTextoRunico extends StatelessWidget {
  const CampoTextoRunico({
    super.key,
    required this.controller,
    required this.etiqueta,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  final TextEditingController controller;
  final String etiqueta;
  final String hint;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            fontFamily: TemaApp.fuente,
            color: TemaApp.textoSecundario,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontFamily: TemaApp.fuente,
            color: TemaApp.tinta,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 13,
            ),
            filled: true,
            fillColor: TemaApp.fondoOscuro,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: TemaApp.borde),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: TemaApp.ambar, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}
