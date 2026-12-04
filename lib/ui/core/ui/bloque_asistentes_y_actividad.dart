import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_paso_numero.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/tarjeta_seccion_reserva.dart';
import 'package:flutter/material.dart';

class BloqueAsistentesYActividad extends StatelessWidget {
  const BloqueAsistentesYActividad({
    super.key,
    required this.asistentes,
    required this.actividadController,
    required this.onRestar,
    required this.onSumar,
    required this.onCambiarActividad,
  });

  final int asistentes;
  final TextEditingController actividadController;
  final VoidCallback onRestar;
  final VoidCallback onSumar;
  final ValueChanged<String> onCambiarActividad;

  @override
  Widget build(BuildContext context) {
    return TarjetaSeccionReserva(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.ambar,
                esTiwaz: true,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'PERSONAS Y ACTIVIDAD',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Número de personas',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              BotonPasoNumero(
                icon: Icons.remove,
                tooltip: 'Restar una persona',
                onTap: onRestar,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$asistentes',
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              BotonPasoNumero(
                icon: Icons.add,
                tooltip: 'Añadir una persona',
                onTap: onSumar,
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: actividadController,
            onChanged: onCambiarActividad,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Actividad (ej. Reunión de clan, ensayo...)',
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
      ),
    );
  }
}
