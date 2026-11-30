import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:flutter/material.dart';

class BotonInvitadoRunico extends StatelessWidget {
  const BotonInvitadoRunico({
    super.key,
    required this.onPressed,
    this.etiqueta = 'Continuar como invitado',
    this.cargando = false,
  });

  final VoidCallback? onPressed;
  final String etiqueta;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    final bool deshabilitado = cargando || onPressed == null;

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: deshabilitado ? null : onPressed,
          splashColor: TemaApp.ambar.withValues(alpha: 0.18),
          highlightColor: TemaApp.ambar.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: deshabilitado
                    ? TemaApp.borde
                    : TemaApp.ambar.withValues(alpha: 0.70),
                width: 1.3,
              ),
              boxShadow: deshabilitado
                  ? null
                  : [
                      BoxShadow(
                        color: TemaApp.ambar.withValues(alpha: 0.12),
                        blurRadius: 12,
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InsigniaRunicaEspacio(
                  color: deshabilitado
                      ? TemaApp.textoSecundario
                      : TemaApp.ambar,
                  esTiwaz: true,
                  tamano: 18,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    etiqueta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: TemaApp.fuente,
                      color: deshabilitado
                          ? TemaApp.textoSecundario
                          : TemaApp.ambar,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
