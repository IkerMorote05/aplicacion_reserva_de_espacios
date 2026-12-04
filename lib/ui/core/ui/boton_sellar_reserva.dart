import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class BotonSellarReserva extends StatelessWidget {
  const BotonSellarReserva({
    super.key,
    required this.cargando,
    required this.onPressed,
    this.habilitado = true,
    this.etiqueta = 'Confirmar reserva',
  });

  final bool cargando;
  final VoidCallback onPressed;
  final bool habilitado;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final Color colorAccion = habilitado
        ? TemaApp.ambar
        : TemaApp.textoSecundario;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: cargando || !habilitado ? null : onPressed,
          splashColor: TemaApp.ambar.withValues(alpha: 0.2),
          highlightColor: TemaApp.ambar.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colorAccion.withValues(alpha: 0.85),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: colorAccion.withValues(alpha: 0.14),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Center(
              child: cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: TemaApp.ambar,
                      ),
                    )
                  : Text(
                      etiqueta,
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: colorAccion,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
