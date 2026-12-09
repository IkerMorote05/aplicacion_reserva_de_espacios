import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:flutter/material.dart';

class FilaDatoRunica extends StatelessWidget {
  const FilaDatoRunica({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.acento,
  });

  final String etiqueta;
  final String valor;
  final Color acento;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InsigniaRunicaEspacio(
          color: acento.withValues(alpha: 0.8),
          esTiwaz: false,
          tamano: 14,
        ),
        const SizedBox(width: 10),
        Text(
          '$etiqueta: ',
          style: const TextStyle(
            fontFamily: TemaApp.fuente,
            color: TemaApp.textoSecundario,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            valor,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
