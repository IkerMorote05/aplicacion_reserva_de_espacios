import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class SelectorFechaRunico extends StatelessWidget {
  const SelectorFechaRunico({
    super.key,
    required this.fecha,
    required this.onTap,
  });

  final DateTime? fecha;
  final VoidCallback onTap;

  String _formatearFecha() {
    if (fecha == null) return 'Elegir fecha';
    final String dia = fecha!.day.toString().padLeft(2, '0');
    final String mes = fecha!.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha!.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TemaApp.fondoOscuro,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: TemaApp.borde),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.cake_outlined,
                size: 18,
                color: TemaApp.ambar,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _formatearFecha(),
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: fecha == null
                        ? TemaApp.textoSecundario
                        : TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Text(
                'Calendario',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
