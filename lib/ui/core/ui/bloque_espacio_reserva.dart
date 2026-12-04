import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/tarjeta_seccion_reserva.dart';
import 'package:flutter/material.dart';

class BloqueEspacioReserva extends StatelessWidget {
  const BloqueEspacioReserva({
    super.key,
    required this.espacios,
    required this.seleccionado,
    required this.tarifaHoraTexto,
    required this.onSeleccionar,
  });

  final List<EspacioDto> espacios;
  final EspacioDto? seleccionado;
  final String tarifaHoraTexto;
  final ValueChanged<EspacioDto?> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return TarjetaSeccionReserva(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: true,
                tamano: 15,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ESPACIO',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.textoSecundario,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Text(
                tarifaHoraTexto,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (espacios.isEmpty)
            const Text(
              'No hay espacios disponibles.',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
              ),
            )
          else
            DropdownButtonFormField<EspacioDto>(
              initialValue: seleccionado,
              isExpanded: true,
              dropdownColor: TemaApp.superficie,
              iconEnabledColor: TemaApp.ambar,
              style: const TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.tinta,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: TemaApp.fondoOscuro,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: TemaApp.borde),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: TemaApp.ambar,
                    width: 1.4,
                  ),
                ),
              ),
              items: espacios
                  .map(
                    (EspacioDto espacio) => DropdownMenuItem<EspacioDto>(
                      value: espacio,
                      child: Text(
                        espacio.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onSeleccionar,
            ),
        ],
      ),
    );
  }
}
