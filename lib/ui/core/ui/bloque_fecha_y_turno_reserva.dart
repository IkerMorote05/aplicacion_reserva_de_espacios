import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_paso_numero.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/tarjeta_seccion_reserva.dart';
import 'package:flutter/material.dart';

class BloqueFechaYTurnoReserva extends StatelessWidget {
  const BloqueFechaYTurnoReserva({
    super.key,
    required this.fechaInicioTexto,
    required this.fechaFinTexto,
    required this.cantidadDias,
    required this.diaCompleto,
    required this.franjas,
    required this.franjaSeleccionada,
    required this.onElegirFecha,
    required this.onCambiarDias,
    required this.onAlternarDiaCompleto,
    required this.onSeleccionarFranja,
    this.motivoDisponibilidad,
  });

  final String fechaInicioTexto;
  final String fechaFinTexto;
  final int cantidadDias;
  final bool diaCompleto;
  final List<String> franjas;
  final String franjaSeleccionada;
  final VoidCallback onElegirFecha;
  final ValueChanged<int> onCambiarDias;
  final ValueChanged<bool> onAlternarDiaCompleto;
  final ValueChanged<String> onSeleccionarFranja;
  final String? motivoDisponibilidad;

  @override
  Widget build(BuildContext context) {
    final String etiquetaFecha = cantidadDias > 1
        ? '$fechaInicioTexto  →  $fechaFinTexto'
        : fechaInicioTexto;

    return TarjetaSeccionReserva(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.ambar,
                esTiwaz: false,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'CALENDARIO Y DURACIÓN',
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
          Material(
            color: TemaApp.fondoOscuro,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onElegirFecha,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TemaApp.borde),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: TemaApp.ambar,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        etiquetaFecha,
                        style: const TextStyle(
                          fontFamily: TemaApp.fuente,
                          color: TemaApp.tinta,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Número de días',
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
                tooltip: 'Restar un día',
                onTap: () => onCambiarDias(-1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$cantidadDias ${cantidadDias == 1 ? 'día' : 'días'}',
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              BotonPasoNumero(
                icon: Icons.add,
                tooltip: 'Añadir un día',
                onTap: () => onCambiarDias(1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Día completo',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: diaCompleto,
                activeThumbColor: TemaApp.ambar,
                activeTrackColor: TemaApp.fondoOscuro,
                onChanged: onAlternarDiaCompleto,
              ),
            ],
          ),
          if (!diaCompleto) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: franjas.map((franja) {
                final bool activa = franja == franjaSeleccionada;
                final Color bordeColor = activa ? TemaApp.ambar : TemaApp.borde;
                return Material(
                  color: activa ? TemaApp.fondoOscuro : TemaApp.superficie,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSeleccionarFranja(franja),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: bordeColor,
                          width: activa ? 1.4 : 1.0,
                        ),
                      ),
                      child: Text(
                        franja,
                        style: TextStyle(
                          fontFamily: TemaApp.fuente,
                          color: activa ? TemaApp.ambar : TemaApp.tinta,
                          fontSize: 13,
                          fontWeight: activa
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (motivoDisponibilidad != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TemaApp.ambar.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: TemaApp.ambar.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.event_busy, color: TemaApp.ambar, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      motivoDisponibilidad!,
                      style: const TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
