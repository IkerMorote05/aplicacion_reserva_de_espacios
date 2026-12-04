import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/models/reserva_dto.dart';
import 'package:flutter/material.dart';

class ReservaUsuarioCard extends StatelessWidget {
  const ReservaUsuarioCard({
    super.key,
    required this.reserva,
    required this.espacioNombre,
    required this.onModificar,
    required this.onCancelar,
  });

  final ReservaDto reserva;
  final String espacioNombre;
  final VoidCallback onModificar;
  final VoidCallback onCancelar;

  String _fechaHora(DateTime fecha) {
    final String dia = fecha.day.toString().padLeft(2, '0');
    final String mes = fecha.month.toString().padLeft(2, '0');
    final String hora = fecha.hour.toString().padLeft(2, '0');
    final String minuto = fecha.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year} · $hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime inicio = DateTime.parse(reserva.inicioIso);
    final DateTime fin = DateTime.parse(reserva.finIso);
    final String estado = switch (reserva.codigoEstado) {
      CodigoEstado.CONF => 'Confirmada',
      CodigoEstado.PEND => 'Pendiente',
      CodigoEstado.CAND => 'Cancelada',
    };
    final Color colorEstado = switch (reserva.codigoEstado) {
      CodigoEstado.CONF => TemaApp.azul,
      CodigoEstado.PEND => TemaApp.ambar,
      CodigoEstado.CAND => TemaApp.textoSecundario,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorEstado.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(color: colorEstado.withValues(alpha: 0.10), blurRadius: 14),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  espacioNombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: TemaApp.fondoOscuro,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colorEstado.withValues(alpha: 0.65),
                  ),
                ),
                child: Text(
                  estado,
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: colorEstado,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reserva.actividad,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          _DatoReserva(
            icono: Icons.schedule,
            texto: '${_fechaHora(inicio)} – ${_fechaHora(fin)}',
          ),
          const SizedBox(height: 6),
          _DatoReserva(
            icono: Icons.people_outline,
            texto:
                '${reserva.asistentes} asistentes · '
                '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2).replaceAll('.', ',')} '
                '${reserva.moneda}',
          ),
          if (reserva.serviciosContratados.isNotEmpty) ...[
            const SizedBox(height: 6),
            _DatoReserva(
              icono: Icons.add_circle_outline,
              texto: reserva.serviciosContratados
                  .map((servicio) => servicio.nombre)
                  .join(', '),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: onModificar,
                style: TextButton.styleFrom(foregroundColor: TemaApp.ambar),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Modificar'),
              ),
              TextButton.icon(
                onPressed: onCancelar,
                style: TextButton.styleFrom(
                  foregroundColor: TemaApp.textoSecundario,
                ),
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Cancelar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatoReserva extends StatelessWidget {
  const _DatoReserva({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 16, color: TemaApp.textoSecundario),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
