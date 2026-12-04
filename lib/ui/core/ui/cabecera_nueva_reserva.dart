import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:flutter/material.dart';

class CabeceraNuevaReserva extends StatelessWidget {
  const CabeceraNuevaReserva({
    super.key,
    required this.onVolver,
    this.esEdicion = false,
  });

  final VoidCallback onVolver;
  final bool esEdicion;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tooltip(
          message: 'Volver a espacios',
          child: Material(
            color: TemaApp.superficie,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onVolver,
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TemaApp.borde),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: TemaApp.tinta,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const InsigniaRunicaEspacio(
          color: TemaApp.ambar,
          esTiwaz: true,
          tamano: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                esEdicion ? 'MODIFICAR RESERVA' : 'NUEVA RESERVA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.tinta,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                esEdicion
                    ? 'Actualiza los datos de tu reserva'
                    : 'Selecciona espacio, fecha y turno',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const AvatarUsuarioRunico(),
      ],
    );
  }
}
