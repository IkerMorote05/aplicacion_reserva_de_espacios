import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class OpcionSeleccionRunica extends StatelessWidget {
  const OpcionSeleccionRunica({
    super.key,
    required this.etiqueta,
    required this.seleccionada,
    required this.onPressed,
  });

  final String etiqueta;
  final bool seleccionada;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionada ? TemaApp.fondoOscuro : TemaApp.superficie,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: seleccionada ? TemaApp.ambar : TemaApp.borde,
              width: seleccionada ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            etiqueta,
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: seleccionada ? TemaApp.ambar : TemaApp.tinta,
              fontSize: 13,
              fontWeight: seleccionada ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
