import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/tarjeta_seccion_reserva.dart';
import 'package:flutter/material.dart';

class BloqueResumenPrecio extends StatelessWidget {
  const BloqueResumenPrecio({
    super.key,
    required this.horas,
    required this.asistentes,
    required this.subtotalEspacio,
    required this.subtotalServicios,
    required this.total,
  });

  final int horas;
  final int asistentes;
  final String subtotalEspacio;
  final String subtotalServicios;
  final String total;

  @override
  Widget build(BuildContext context) {
    return TarjetaSeccionReserva(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'RESUMEN DE COSTE',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          _FilaResumen(etiqueta: 'Espacio ($horas h)', valor: subtotalEspacio),
          const SizedBox(height: 6),
          _FilaResumen(
            etiqueta: 'Servicios extra ($asistentes pers.)',
            valor: subtotalServicios,
          ),
          const Divider(color: TemaApp.borde, height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'TOTAL',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                total,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  const _FilaResumen({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            etiqueta,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontFamily: TemaApp.fuente,
            color: TemaApp.tinta,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
